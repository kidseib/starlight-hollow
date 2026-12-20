// Piece 496 scanner: coplanar/near-coplanar pairs (same criteria as the 458
// Python scanner) and ROOF intersections (a sloped/flat roof surface cutting a
// wall, another roof or the ground) from the live geometry dump written by
// tools/qa/dump_458_geometry.gd.
//
// Run: bun godot/tools/roof_scan_496.mjs <dump dir> <report.txt> [tol_mm]
//
// What it reads: every visible, non-shadow triangle surface node in the dump.
// What it cannot read: MultiMesh scatter instances, hidden nodes, self-overlap
// inside one surface, GPU depth precision. A listed pair is a candidate, not a
// video of flicker.

import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const ZONES = ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"];
const CELL = 0.45;
const MIN_AREA = 2e-5; // m^2 = 0.2 cm^2
const ROOF_MIN_Y = 1.6; // metres above the zone origin
const ROOF_MIN_LEN = 0.15; // metres of intersection segment
// Terrain and scatter nodes are ground, not walls/roofs: a wall entering them
// is a building seated in the ground, not a clip.
const GROUND_NAME = /Walkable|Terrain|Ground|grass|Grass|Scatter|Peak|Hill|Cliff|Water|Sea|sky|Sky|Path|Trail|Petal|Flower|Stone|Rock|Rim|Wall_/;
const ROOF_NAME = /Roof|roof|Canopy|canopy|Gable|gable|Awning|awning|Stall|stall|Kiosk|kiosk|Shed|shed|House|house|Hut|hut|Shop|shop|Booth|booth|Lintel|lintel|Eave|eave/;

function loadZone(dir, zone) {
  const man = JSON.parse(readFileSync(join(dir, zone + ".json"), "utf8"));
  const buf = readFileSync(join(dir, zone + ".bin"));
  const ab = buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength);
  return { man, f32: new Float32Array(ab), i32: new Int32Array(ab) };
}

function matTag(m) {
  if (!m) return "none";
  const c = m.class || "none";
  let t = c === "ShaderMaterial" ? "shader:" + String(m.shader || "").split("/").pop() : c.replace("Material", "");
  if (m.albedo_tex) t += "/tex:" + String(m.albedo_tex).split("/").pop();
  if (m.transparency) t += "/transp" + m.transparency;
  if (m.no_depth_test) t += "/nodepth";
  return t;
}

function triArea2(ax, az, bx, bz, cx, cz) {
  return 0.5 * ((bx - ax) * (cz - az) - (bz - az) * (cx - ax));
}

// Sutherland-Hodgman area of triangle A clipped by triangle B in 2D.
function clipArea(A, B) {
  // A, B: arrays of 3 [x, z]
  let sign = triArea2(B[0][0], B[0][1], B[1][0], B[1][1], B[2][0], B[2][1]);
  let Bp = sign < 0 ? [B[0], B[2], B[1]] : B;
  let out = [A[0], A[1], A[2]];
  for (let i = 0; i < 3 && out.length; i++) {
    const p1 = Bp[i];
    const p2 = Bp[(i + 1) % 3];
    const ex = p2[0] - p1[0], ey = p2[1] - p1[1];
    const inp = out;
    out = [];
    for (let j = 0; j < inp.length; j++) {
      const cur = inp[j];
      const prv = inp[(j + inp.length - 1) % inp.length];
      const dc = ex * (cur[1] - p1[1]) - ey * (cur[0] - p1[0]);
      const dp = ex * (prv[1] - p1[1]) - ey * (prv[0] - p1[0]);
      if (dc >= 0) {
        if (dp < 0) {
          const t = dp / (dp - dc);
          out.push([prv[0] + (cur[0] - prv[0]) * t, prv[1] + (cur[1] - prv[1]) * t]);
        }
        out.push(cur);
      } else if (dp >= 0) {
        const t = dp / (dp - dc);
        out.push([prv[0] + (cur[0] - prv[0]) * t, prv[1] + (cur[1] - prv[1]) * t]);
      }
    }
  }
  let area = 0;
  for (let i = 0; i < out.length; i++) {
    const a = out[i], b = out[(i + 1) % out.length];
    area += a[0] * b[1] - b[0] * a[1];
  }
  return Math.abs(area) * 0.5;
}

// Segment p-q against triangle (a,b,c): returns t in (0,1) or -1.
function segTri(p, q, a, b, c) {
  const dx = q[0] - p[0], dy = q[1] - p[1], dz = q[2] - p[2];
  const e1x = b[0] - a[0], e1y = b[1] - a[1], e1z = b[2] - a[2];
  const e2x = c[0] - a[0], e2y = c[1] - a[1], e2z = c[2] - a[2];
  const hx = dy * e2z - dz * e2y, hy = dz * e2x - dx * e2z, hz = dx * e2y - dy * e2x;
  const det = e1x * hx + e1y * hy + e1z * hz;
  if (Math.abs(det) < 1e-12) return -1;
  const inv = 1 / det;
  const sx = p[0] - a[0], sy = p[1] - a[1], sz = p[2] - a[2];
  const u = inv * (sx * hx + sy * hy + sz * hz);
  if (u < -1e-6 || u > 1 + 1e-6) return -1;
  const qx = sy * e1z - sz * e1y, qy = sz * e1x - sx * e1z, qz = sx * e1y - sy * e1x;
  const v = inv * (dx * qx + dy * qy + dz * qz);
  if (v < -1e-6 || u + v > 1 + 1e-6) return -1;
  const t = inv * (e2x * qx + e2y * qy + e2z * qz);
  if (t < 1e-6 || t > 1 - 1e-6) return -1;
  return t;
}

function triTriSeg(A, B) {
  // A, B: arrays of 3 [x,y,z]
  const pts = [];
  for (let i = 0; i < 3; i++) {
    let t = segTri(A[i], A[(i + 1) % 3], B[0], B[1], B[2]);
    if (t >= 0) pts.push([A[i][0] + (A[(i + 1) % 3][0] - A[i][0]) * t, A[i][1] + (A[(i + 1) % 3][1] - A[i][1]) * t, A[i][2] + (A[(i + 1) % 3][2] - A[i][2]) * t]);
    t = segTri(B[i], B[(i + 1) % 3], A[0], A[1], A[2]);
    if (t >= 0) pts.push([B[i][0] + (B[(i + 1) % 3][0] - B[i][0]) * t, B[i][1] + (B[(i + 1) % 3][1] - B[i][1]) * t, B[i][2] + (B[(i + 1) % 3][2] - B[i][2]) * t]);
  }
  if (pts.length < 2) return null;
  let best = 0, bp = null;
  for (let i = 0; i < pts.length; i++) for (let j = i + 1; j < pts.length; j++) {
    const d = Math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1], pts[i][2] - pts[j][2]);
    if (d > best) { best = d; bp = [(pts[i][0] + pts[j][0]) / 2, (pts[i][1] + pts[j][1]) / 2, (pts[i][2] + pts[j][2]) / 2]; }
  }
  if (best < 1e-4) return null;
  return [best, bp];
}

function scanZone(dir, zone, tolMM, want) {
  const t0 = Date.now();
  const { man, f32, i32 } = loadZone(dir, zone);
  const nodes = man.nodes;
  const items = [];
  for (let ni = 0; ni < nodes.length; ni++) {
    const n = nodes[ni];
    if (n.kind !== "mesh") continue;
    if (!n.visible) continue;
    const groups = n.groups || [];
    if (groups.includes("contact_shadow") || String(n.name).startsWith("ContactShadow")) continue;
    const x = n.xform;
    for (let si = 0; si < (n.surfaces || []).length; si++) {
      const s = n.surfaces[si];
      if ((s.prim ?? 3) !== 3 || s.i_count < 3) continue;
      const vc = s.v_count, ic = s.i_count;
      const vBase = s.v_off / 4, iBase = s.i_off / 4;
      const M = ic / 3;
      const P = new Float64Array(M * 9);
      for (let t = 0; t < M; t++) {
        for (let k = 0; k < 3; k++) {
          const vi = i32[iBase + t * 3 + k] * 3;
          const lx = f32[vBase + vi], ly = f32[vBase + vi + 1], lz = f32[vBase + vi + 2];
          P[t * 9 + k * 3] = lx * x[0] + ly * x[3] + lz * x[6] + x[9];
          P[t * 9 + k * 3 + 1] = lx * x[1] + ly * x[4] + lz * x[7] + x[10];
          P[t * 9 + k * 3 + 2] = lx * x[2] + ly * x[5] + lz * x[8] + x[11];
        }
      }
      items.push({ name: String(n.name), path: String(n.path || ""), mat: matTag(s.mat), P, tris: M, groups });
    }
  }
  // Flatten triangles.
  let totalTris = 0;
  for (const it of items) totalTris += it.tris;
  const TP = new Float64Array(totalTris * 9);
  const owner = new Int32Array(totalTris);
  const cen = new Float64Array(totalTris * 3);
  const nrm = new Float64Array(totalTris * 3);
  const dpl = new Float64Array(totalTris);
  const rad = new Float64Array(totalTris);
  const mn = new Float64Array(totalTris * 3);
  const mx = new Float64Array(totalTris * 3);
  let ti = 0;
  for (let oi = 0; oi < items.length; oi++) {
    const it = items[oi];
    for (let t = 0; t < it.tris; t++, ti++) {
      owner[ti] = oi;
      const b = ti * 9;
      for (let k = 0; k < 9; k++) TP[b + k] = it.P[t * 9 + k];
      const ax = it.P[t * 9], ay = it.P[t * 9 + 1], az = it.P[t * 9 + 2];
      const bx = it.P[t * 9 + 3], by = it.P[t * 9 + 4], bz = it.P[t * 9 + 5];
      const cx = it.P[t * 9 + 6], cy = it.P[t * 9 + 7], cz = it.P[t * 9 + 8];
      cen[ti * 3] = (ax + bx + cx) / 3; cen[ti * 3 + 1] = (ay + by + cy) / 3; cen[ti * 3 + 2] = (az + bz + cz) / 3;
      const ux = bx - ax, uy = by - ay, uz = bz - az, vx = cx - ax, vy = cy - ay, vz = cz - az;
      let nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
      const ln = Math.hypot(nx, ny, nz);
      if (ln > 1e-12) { nx /= ln; ny /= ln; nz /= ln; }
      nrm[ti * 3] = nx; nrm[ti * 3 + 1] = ny; nrm[ti * 3 + 2] = nz;
      dpl[ti] = nx * ax + ny * ay + nz * az;
      const cx0 = cen[ti * 3], cy0 = cen[ti * 3 + 1], cz0 = cen[ti * 3 + 2];
      let r2 = 0;
      for (let k = 0; k < 3; k++) {
        const ddx = it.P[t * 9 + k * 3] - cx0, ddy = it.P[t * 9 + k * 3 + 1] - cy0, ddz = it.P[t * 9 + k * 3 + 2] - cz0;
        r2 = Math.max(r2, ddx * ddx + ddy * ddy + ddz * ddz);
      }
      rad[ti] = Math.sqrt(r2);
      for (let c = 0; c < 3; c++) {
        const p0 = it.P[t * 9 + c], p1 = it.P[t * 9 + 3 + c], p2 = it.P[t * 9 + 6 + c];
        mn[ti * 3 + c] = Math.min(p0, p1, p2);
        mx[ti * 3 + c] = Math.max(p0, p1, p2);
      }
    }
  }

  // ---------- A. coplanar / near-coplanar pairs ----------
  const tol = tolMM / 1000;
  const cells = new Map();
  const big = [];
  const keyOf = (cx, cz) => cx * 100003 + cz;
  for (let t = 0; t < totalTris; t++) {
    const lo0 = Math.floor(mn[t * 3] / CELL), hi0 = Math.floor(mx[t * 3] / CELL);
    const lo2 = Math.floor(mn[t * 3 + 2] / CELL), hi2 = Math.floor(mx[t * 3 + 2] / CELL);
    const n = (hi0 - lo0 + 1) * (hi2 - lo2 + 1);
    if (n > 900) { big.push(t); continue; }
    for (let cx = lo0; cx <= hi0; cx++) for (let cz = lo2; cz <= hi2; cz++) {
      const k = keyOf(cx, cz);
      let arr = cells.get(k);
      if (!arr) { arr = []; cells.set(k, arr); }
      arr.push(t);
    }
  }
  const seen = new Set();
  const agg = new Map();
  const consider = (a, b) => {
    const oa = owner[a], ob = owner[b];
    if (oa === ob) return;
    const dot = nrm[a * 3] * nrm[b * 3] + nrm[a * 3 + 1] * nrm[b * 3 + 1] + nrm[a * 3 + 2] * nrm[b * 3 + 2];
    // Only same-facing coincident faces z-fight from the same side. Two faces
    // that touch back-to-back (dot <= -0.995) are a hidden contact joint
    // between adjacent blocks: each is back-face culled from the other's side.
    if (dot < 0.995) return;
    const rr = rad[a] + rad[b] + 0.03;
    if (Math.abs(cen[a * 3] - cen[b * 3]) > rr || Math.abs(cen[a * 3 + 1] - cen[b * 3 + 1]) > rr || Math.abs(cen[a * 3 + 2] - cen[b * 3 + 2]) > rr) return;
    // both-way plane distance
    const nax = nrm[a * 3], nay = nrm[a * 3 + 1], naz = nrm[a * 3 + 2];
    const nbx = nrm[b * 3], nby = nrm[b * 3 + 1], nbz = nrm[b * 3 + 2];
    let daMax = 0, dbMax = 0;
    for (let k = 0; k < 3; k++) {
      daMax = Math.max(daMax, Math.abs(TP[b * 9 + k * 3] * nax + TP[b * 9 + k * 3 + 1] * nay + TP[b * 9 + k * 3 + 2] * naz - dpl[a]));
      dbMax = Math.max(dbMax, Math.abs(TP[a * 9 + k * 3] * nbx + TP[a * 9 + k * 3 + 1] * nby + TP[a * 9 + k * 3 + 2] * nbz - dpl[b]));
    }
    const sep = Math.max(daMax, dbMax);
    if (sep > tol) return;
    const lo = a < b ? a : b, hi = a < b ? b : a;
    const key = lo * 1000003 + hi;
    if (seen.has(key)) return;
    seen.add(key);
    return [lo, hi, sep];
  };
  const checkPair = (a, b) => {
    const r = consider(a, b);
    if (!r) return;
    const [ta, tb, sep] = r;
    // project along dominant axis of ta normal
    const nx = Math.abs(nrm[ta * 3]), ny = Math.abs(nrm[ta * 3 + 1]), nz = Math.abs(nrm[ta * 3 + 2]);
    let u = 0, v = 2;
    if (ny >= nx && ny >= nz) { u = 0; v = 2; } else if (nx >= ny && nx >= nz) { u = 1; v = 2; } else { u = 0; v = 1; }
    const A = [[TP[ta * 9 + u], TP[ta * 9 + v]], [TP[ta * 9 + 3 + u], TP[ta * 9 + 3 + v]], [TP[ta * 9 + 6 + u], TP[ta * 9 + 6 + v]]];
    const B = [[TP[tb * 9 + u], TP[tb * 9 + v]], [TP[tb * 9 + 3 + u], TP[tb * 9 + 3 + v]], [TP[tb * 9 + 6 + u], TP[tb * 9 + 6 + v]]];
    // 2D bbox gate
    let amin = Math.min(A[0][0], A[1][0], A[2][0]), amax = Math.max(A[0][0], A[1][0], A[2][0]);
    let bmin = Math.min(B[0][0], B[1][0], B[2][0]), bmax = Math.max(B[0][0], B[1][0], B[2][0]);
    if (amin > bmax + 1e-5 || bmin > amax + 1e-5) return;
    amin = Math.min(A[0][1], A[1][1], A[2][1]); amax = Math.max(A[0][1], A[1][1], A[2][1]);
    bmin = Math.min(B[0][1], B[1][1], B[2][1]); bmax = Math.max(B[0][1], B[1][1], B[2][1]);
    if (amin > bmax + 1e-5 || bmin > amax + 1e-5) return;
    const area = clipArea(A, B);
    if (area < MIN_AREA) return;
    const ia = items[owner[ta]], ib = items[owner[tb]];
    const ka = ia.name + " [" + ia.path.replace(/\/[^/]*$/, "") + "] " + ia.mat;
    const kb = ib.name + " [" + ib.path.replace(/\/[^/]*$/, "") + "] " + ib.mat;
    const kk = ka <= kb ? ka + " || " + kb : kb + " || " + ka;
    let rec = agg.get(kk);
    const sample = [(TP[ta * 9] + TP[tb * 9]) / 2, (TP[ta * 9 + 1] + TP[tb * 9 + 1]) / 2, (TP[ta * 9 + 2] + TP[tb * 9 + 2]) / 2];
    if (!rec) { rec = { key: kk, count: 0, area: 0, max_sep: 0, min_sep: 9, sample }; agg.set(kk, rec); }
    rec.count++;
    rec.area += area;
    rec.max_sep = Math.max(rec.max_sep, sep);
    rec.min_sep = Math.min(rec.min_sep, sep);
  };
  for (const arr of cells.values()) {
    const k = arr.length;
    if (k < 2) continue;
    for (let i = 0; i < k; i++) for (let j = i + 1; j < k; j++) checkPair(arr[i], arr[j]);
  }
  for (const t of big) for (let j = 0; j < totalTris; j++) {
    if (j === t) continue;
    if (mn[t * 3] <= mx[j * 3] && mn[j * 3] <= mx[t * 3] && mn[t * 3 + 2] <= mx[j * 3 + 2] && mn[j * 3 + 2] <= mx[t * 3 + 2]) checkPair(t, j);
  }
  const copRows = [...agg.values()].sort((a, b) => b.area - a.area);
  let copTris = 0;
  for (const r of copRows) copTris += r.count;
  const tCop = Date.now();

  // ---------- B. roof intersections ----------
  // Roof triangle: upward-facing, tilted or flat (n.y >= 0.35), centre at or
  // above ROOF_MIN_Y, and its node is not a ground/scatter node.
  const isGroundNode = (it) => GROUND_NAME.test(it.name) || GROUND_NAME.test(it.path);
  const roofTris = [];
  const nonGroundTris = [];
  for (let t = 0; t < totalTris; t++) {
    const it = items[owner[t]];
    if (isGroundNode(it)) continue;
    nonGroundTris.push(t);
    if (nrm[t * 3 + 1] >= 0.35 && cen[t * 3 + 1] >= ROOF_MIN_Y) roofTris.push(t);
  }
  // Cells of non-ground triangles for candidate lookup.
  const gcells = new Map();
  for (const t of nonGroundTris) {
    const lo0 = Math.floor((mn[t * 3] - 0.05) / CELL), hi0 = Math.floor((mx[t * 3] + 0.05) / CELL);
    const lo1 = Math.floor((mn[t * 3 + 1] - 0.05) / CELL), hi1 = Math.floor((mx[t * 3 + 1] + 0.05) / CELL);
    const lo2 = Math.floor((mn[t * 3 + 2] - 0.05) / CELL), hi2 = Math.floor((mx[t * 3 + 2] + 0.05) / CELL);
    if ((hi0 - lo0 + 1) * (hi1 - lo1 + 1) * (hi2 - lo2 + 1) > 600) continue;
    for (let cx = lo0; cx <= hi0; cx++) for (let cy = lo1; cy <= hi1; cy++) for (let cz = lo2; cz <= hi2; cz++) {
      const k = (cx * 1009 + cy) * 100003 + cz;
      let arr = gcells.get(k);
      if (!arr) { arr = []; gcells.set(k, arr); }
      arr.push(t);
    }
  }
  const roofAgg = new Map();
  const roofSeen = new Set();
  const triA = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  const triB = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  const fill = (T, P, t) => {
    for (let k = 0; k < 3; k++) { T[k][0] = P[t * 9 + k * 3]; T[k][1] = P[t * 9 + k * 3 + 1]; T[k][2] = P[t * 9 + k * 3 + 2]; }
  };
  for (const r of roofTris) {
    const lo0 = Math.floor((mn[r * 3] - ROOF_MIN_LEN) / CELL), hi0 = Math.floor((mx[r * 3] + ROOF_MIN_LEN) / CELL);
    const lo1 = Math.floor((mn[r * 3 + 1] - ROOF_MIN_LEN) / CELL), hi1 = Math.floor((mx[r * 3 + 1] + ROOF_MIN_LEN) / CELL);
    const lo2 = Math.floor((mn[r * 3 + 2] - ROOF_MIN_LEN) / CELL), hi2 = Math.floor((mx[r * 3 + 2] + ROOF_MIN_LEN) / CELL);
    const cand = new Set();
    for (let cx = lo0; cx <= hi0; cx++) for (let cy = lo1; cy <= hi1; cy++) for (let cz = lo2; cz <= hi2; cz++) {
      const arr = gcells.get((cx * 1009 + cy) * 100003 + cz);
      if (arr) for (const x of arr) cand.add(x);
    }
    fill(triA, TP, r);
    const rny = nrm[r * 3 + 1], rnx = nrm[r * 3], rnz = nrm[r * 3 + 2];
    for (const o of cand) {
      if (o === r) continue;
      const or = owner[r], oo = owner[o];
      if (or === oo) continue;
      // no crossing between a roof and a vertical or another roof with a
      // different slope: coplanar pairs are section A
      const nd = Math.abs(nrm[r * 3] * nrm[o * 3] + nrm[r * 3 + 1] * nrm[o * 3 + 1] + nrm[r * 3 + 2] * nrm[o * 3 + 2]);
      if (nd >= 0.995) continue;
      if (mn[r * 3] > mx[o * 3] || mn[o * 3] > mx[r * 3]) continue;
      if (mn[r * 3 + 1] > mx[o * 3 + 1] || mn[o * 3 + 1] > mx[r * 3 + 1]) continue;
      if (mn[r * 3 + 2] > mx[o * 3 + 2] || mn[o * 3 + 2] > mx[r * 3 + 2]) continue;
      const rn = roofTris.indexOf(o) >= 0;
      fill(triB, TP, o);
      const res = triTriSeg(triA, triB);
      if (!res) continue;
      const [len, mid] = res;
      if (len < ROOF_MIN_LEN || mid[1] < ROOF_MIN_Y) continue;
      // roof vs roof only when both are roofs; roof vs a wall only when the
      // other tri is steeper than 45 degrees (not a flat top/deck)
      const ony = Math.abs(nrm[o * 3 + 1]);
      if (rn && ony >= 0.35 && nd >= 0.995) continue;
      if (rn && ony >= 0.35 && Math.abs(rny - nrm[o * 3 + 1]) < 0.08 && nd > 0.9) continue;
      if (!rn && ony >= 0.7) continue;
      const lo = r < o ? r : o, hi = r < o ? o : r;
      const k2 = lo * 1000003 + hi;
      if (roofSeen.has(k2)) continue;
      roofSeen.add(k2);
      const ia = items[or], ib = items[oo];
      const ka = ia.name + " [" + ia.path.replace(/\/[^/]*$/, "") + "]";
      const kb = ib.name + " [" + ib.path.replace(/\/[^/]*$/, "") + "]";
      const kk = ka <= kb ? ka + " || " + kb : kb + " || " + ka;
      let rec = roofAgg.get(kk);
      if (!rec) { rec = { key: kk, count: 0, len: 0, max_len: 0, sample: mid, y: mid[1] }; roofAgg.set(kk, rec); }
      rec.count++;
      rec.len += len;
      if (len > rec.max_len) { rec.max_len = len; rec.sample = mid; }
    }
  }
  const roofRows = [...roofAgg.values()].sort((a, b) => b.len - a.len);
  const tRoof = Date.now();
  return { zone, totalTris, items: items.length, copRows, copTris, roofRows, roofTris: roofTris.length, tCop: tCop - t0, tRoof: tRoof - tCop };
}

const dump = process.argv[2];
const report = process.argv[3] || join(dump, "..", "scan.txt");
const tolMM = process.argv[4] ? parseFloat(process.argv[4]) : 15.0;
const zones = process.argv[5] ? process.argv[5].split(",") : ZONES;
const out = ["Starlight Hollow piece 496 scan", "dump dir: " + dump, "tolerances: |nA.nB|>=0.995, both-way plane distance <= " + tolMM + " mm, projected overlap >= 0.2 cm2; roof = non-ground triangle with n.y>=0.35 and centre y>=" + ROOF_MIN_Y + " m, crossing length >= " + ROOF_MIN_LEN + " m", ""];
const summary = [];
for (const z of zones) {
  let res;
  try { res = scanZone(dump, z, tolMM, true); } catch (e) { out.push("ZONE " + z + ": " + e.message); continue; }
  summary.push(res);
  out.push("=".repeat(100));
  out.push("ZONE " + z);
  out.push("  visible triangles=" + res.totalTris + " surfaces=" + res.items);
  out.push("");
  out.push("  2) COPLANAR / NEAR-COPLANAR OVERLAPPING SURFACE PAIRS <= " + tolMM + " mm: " + res.copRows.length + " node/surface pair(s), " + res.copTris + " triangle pairs");
  out.push("     maxsep_mm  area_cm2  minsep_mm   tris  A node [parent] mat  ||  B node [parent] mat  sample(x,y,z)");
  for (const r of res.copRows.slice(0, 60)) {
    out.push("     " + (r.max_sep * 1000).toFixed(2).padStart(8) + " " + (r.area * 1e4).toFixed(2).padStart(10) + " " + (r.min_sep * 1000).toFixed(2).padStart(8) + " " + String(r.count).padStart(6) + "  " + r.key + "  (" + r.sample.map((v) => v.toFixed(2)).join(", ") + ")");
  }
  out.push("");
  out.push("  5) ROOF INTERSECTIONS (roof triangles " + res.roofTris + "): " + res.roofRows.length + " node pair(s)");
  for (const r of res.roofRows.slice(0, 60)) {
    out.push("     crossings=" + String(r.count).padStart(4) + " total_len=" + r.len.toFixed(2).padStart(6) + " m max_len=" + r.max_len.toFixed(2) + " m  " + r.key + "  at (" + r.sample.map((v) => v.toFixed(2)).join(", ") + ")");
  }
  out.push("");
  console.log(`zone ${z}: coplanar pairs=${res.copRows.length} tri_pairs=${res.copTris} roof_pairs=${res.roofRows.length} roof_tris=${res.roofTris} (${res.tCop} ms cop, ${res.tRoof} ms roof)`);
}
out.splice(3, 0, "SUMMARY", ...summary.map((s) => `  ${s.zone.padEnd(7)} tris=${String(s.totalTris).padEnd(7)} surfaces=${String(s.items).padEnd(5)} coplanar_pairs=${String(s.copRows.length).padEnd(5)} coplanar_tri_pairs=${String(s.copTris).padEnd(6)} roof_triangles=${String(s.roofTris).padEnd(6)} roof_crossing_node_pairs=${s.roofRows.length}`), "");
writeFileSync(report, out.join("\n") + "\n");
console.log("report", report);
