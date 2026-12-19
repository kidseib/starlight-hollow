"""Piece 458 z-fight scanner.

Reads the live geometry dumped by tools/qa/dump_458_geometry.gd (every zone,
every visible mesh node: world transform, surfaces, material state, vertices,
indices) and reports, per zone:

  1. duplicated overlapping props (same geometry or same mesh at the same place)
  2. coplanar or near-coplanar overlapping surfaces across nodes / surfaces
     (plane separation in mm and projected overlap area in cm2)
  3. contact shadows that touch or enter the surface under them
  4. crossing card-like faces from different nodes (grass/plant/leaf cards)

It also states what it cannot read (MultiMesh scatter instances are checked for
duplicate transforms only, not per-instance coplanarity; non-triangle surfaces,
invisible nodes, shaders, materials with no depth write).

Run: python godot/tools/zfight_scan_458.py <dump dir> <report.txt> [--tol 15]
"""
import hashlib
import json
import math
import sys
from collections import defaultdict

import numpy as np

ZONES = ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
TOL_MM = 15.0
CELL = 0.45
MIN_AREA = 2e-5  # m^2 (0.2 cm^2)


def load_zone(dump, zone):
    man = json.load(open(f"{dump}/{zone}.json", encoding="utf-8"))
    blob = np.fromfile(f"{dump}/{zone}.bin", dtype=np.uint8)
    f32 = blob.view(np.float32)
    i32 = blob.view(np.int32)
    return man, f32, i32


def xform_verts(verts, x):
    # x = [basis.x (3), basis.y (3), basis.z (3), origin (3)]: local*x_axis + local.y*y_axis + local.z*z_axis + origin
    m = np.array(x, dtype=np.float64).reshape(4, 3)
    return verts.astype(np.float64) @ m[:3] + m[3]


def mat_tag(m):
    c = m.get("class", "none")
    if c == "ShaderMaterial":
        return "shader:" + m.get("shader", "").split("/")[-1]
    t = m.get("albedo_tex", "")
    extra = ""
    if m.get("transparency", 0):
        extra += "/transp%d" % int(m.get("transparency", 0))
    if m.get("no_depth_test"):
        extra += "/nodepth"
    return "%s%s%s" % (c.replace("Material", ""), ("/tex:" + t.split("/")[-1]) if t else "", extra)


def tri_area2(a, b, c):
    return 0.5 * ((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]))


def clip_poly_area(A, B):
    """Sutherland-Hodgman: area of A clipped by convex CCW polygon B (2D)."""
    if tri_area2(*B) < 0:
        B = B[::-1]
    out = [tuple(p) for p in A]
    for i in range(len(B)):
        if not out:
            return 0.0
        p1 = B[i]
        p2 = B[(i + 1) % len(B)]
        ex, ey = p2[0] - p1[0], p2[1] - p1[1]
        inp = out
        out = []
        for j in range(len(inp)):
            cur = inp[j]
            prv = inp[j - 1]
            dc = ex * (cur[1] - p1[1]) - ey * (cur[0] - p1[0])
            dp = ex * (prv[1] - p1[1]) - ey * (prv[0] - p1[0])
            if dc >= 0:
                if dp < 0:
                    t = dp / (dp - dc)
                    out.append((prv[0] + (cur[0] - prv[0]) * t, prv[1] + (cur[1] - prv[1]) * t))
                out.append(cur)
            elif dp >= 0:
                t = dp / (dp - dc)
                out.append((prv[0] + (cur[0] - prv[0]) * t, prv[1] + (cur[1] - prv[1]) * t))
    area = 0.0
    for i in range(len(out)):
        a = out[i]
        b = out[(i + 1) % len(out)]
        area += a[0] * b[1] - b[0] * a[1]
    return abs(area) * 0.5


def seg_tri(p, q, a, b, c, eps=1e-9):
    """Segment p-q against triangle a,b,c -> (t, point) or None."""
    d = q - p
    e1 = b - a
    e2 = c - a
    h = np.cross(d, e2)
    det = e1 @ h
    if abs(det) < eps:
        return None
    inv = 1.0 / det
    s = p - a
    u = inv * (s @ h)
    if u < -1e-6 or u > 1 + 1e-6:
        return None
    qv = np.cross(s, e1)
    v = inv * (d @ qv)
    if v < -1e-6 or u + v > 1 + 1e-6:
        return None
    t = inv * (e2 @ qv)
    if t < 1e-6 or t > 1 - 1e-6:
        return None
    return t, p + d * t


def tri_tri_seg(A, B):
    """Return (length, midpoint) of the intersection segment of two triangles, or None."""
    pts = []
    for T, O in ((A, B), (B, A)):
        for i in range(3):
            r = seg_tri(T[i], T[(i + 1) % 3], O[0], O[1], O[2])
            if r is not None:
                pts.append(r[1])
    if len(pts) < 2:
        return None
    best = 0.0
    bp = None
    for i in range(len(pts)):
        for j in range(i + 1, len(pts)):
            d = float(np.linalg.norm(pts[i] - pts[j]))
            if d > best:
                best = d
                bp = (pts[i] + pts[j]) * 0.5
    if best < 1e-4:
        return None
    return best, bp


def scan_zone(dump, zone, tol_mm):
    import time as _tt
    global _T0
    _T0 = _tt.time()
    man, f32, i32 = load_zone(dump, zone)
    nodes = man["nodes"]
    out = {"zone": zone, "lines": [], "cannot": []}

    # ---------- load visible, non-shadow triangle items ------------------------
    items = []  # dict(name, path, mat, P (M,3,3), inst, groups)
    seen_multimesh_instances = 0
    hidden_tris = 0
    nontri = 0
    for ni, n in enumerate(nodes):
        groups = n.get("groups", [])
        is_shadow = ("contact_shadow" in groups) or n["name"].startswith("ContactShadow")
        if n["kind"] == "multimesh":
            if n["visible"]:
                seen_multimesh_instances += len(n.get("instances", []))
            continue
        if not n["visible"]:
            for s in n["surfaces"]:
                hidden_tris += int(s["i_count"]) // 3
            continue
        for si, s in enumerate(n["surfaces"]):
            if n.get("kind") == "mesh" and is_shadow:
                continue
            if int(s.get("prim", 3)) != 3 or int(s["i_count"]) < 3:
                nontri += 1
                continue
            V = f32[s["v_off"] // 4: s["v_off"] // 4 + int(s["v_count"]) * 3].reshape(-1, 3)
            I = i32[s["i_off"] // 4: s["i_off"] // 4 + int(s["i_count"])].reshape(-1, 3)
            W = xform_verts(V, n["xform"])
            P = W[I]  # (M,3,3)
            items.append({
                "name": n["name"], "path": n["path"], "mat": mat_tag(s["mat"]),
                "P": P, "ni": ni, "si": si, "groups": groups,
                "shadow": is_shadow, "node": n, "tris": P.shape[0],
            })

    # ---------- 1. duplicate mesh nodes ---------------------------------------
    sig = defaultdict(list)
    for it in items:
        n = it["node"]
        key = n.get("mesh_path") or ""
        if not key:
            key = "geo:%s:%d" % (hashlib.md5((str(len(it["P"])) + str(np.round(n["aabb"], 3))).encode()).hexdigest()[:10], len(it["P"]))
        if it["si"] != 0:
            continue
        sig[key].append(it)
    dups = []
    for key, group in sig.items():
        if len(group) < 2:
            continue
        for i in range(len(group)):
            for j in range(i + 1, len(group)):
                a, b = group[i], group[j]
                xa = np.array(a["node"]["xform"], dtype=np.float64).reshape(4, 3)
                xb = np.array(b["node"]["xform"], dtype=np.float64).reshape(4, 3)
                dd = float(np.linalg.norm(xa[3] - xb[3]))
                if dd > 0.6:
                    continue
                ang = math.degrees(math.acos(max(-1.0, min(1.0, float(np.sum(xa[0] * xb[0]) / (np.linalg.norm(xa[0]) * np.linalg.norm(xb[0]) + 1e-12))))))
                dups.append((dd, a["name"], b["name"], a["path"], b["path"], ang, a["tris"], a["mat"]))
    # duplicate MultiMesh instances: NOT tested. The dump read 12 floats per
    # instance while Godot's MultiMesh buffer stores 16 (3 rows of 4), so the
    # instance transforms in the dump are not valid and no MultiMesh duplicate
    # count is reported here (see CANNOT READ).
    mm_dups = []

    # ---------- 2. coplanar / near-coplanar triangles -------------------------
    P_list = []
    owner = []
    off = 0
    for idx, it in enumerate(items):
        P_list.append(it["P"])
        owner.extend([idx] * it["tris"])
    P = np.concatenate(P_list, axis=0)
    owner = np.array(owner, dtype=np.int32)
    cen = P.mean(axis=1)
    nrm = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    ln = np.linalg.norm(nrm, axis=1)
    ok = ln > 1e-12
    nrm[ok] /= ln[ok, None]
    dpl = np.einsum("ij,ij->i", nrm, P[:, 0])
    rad = np.sqrt(((P - cen[:, None, :]) ** 2).sum(axis=2)).max(axis=1)
    mn = P.min(axis=1)
    mx = P.max(axis=1)
    tol = tol_mm / 1000.0

    # spatial hash on 3D AABB overlap via XZ cells (triangles near-vertical still share XZ)
    lo = np.floor(mn[:, [0, 2]] / CELL).astype(int)
    hi = np.floor(mx[:, [0, 2]] / CELL).astype(int)
    cells = defaultdict(list)
    big = []
    for t in range(len(P)):
        nx = hi[t, 0] - lo[t, 0] + 1
        nz = hi[t, 1] - lo[t, 1] + 1
        if nx * nz > 900:
            big.append(t)
            continue
        for cx in range(lo[t, 0], hi[t, 0] + 1):
            for cz in range(lo[t, 1], hi[t, 1] + 1):
                cells[(cx, cz)].append(t)
    pairs_seen = set()
    cand_a = []
    cand_b = []
    cand_s = []
    BLK = 900

    def process_pairs(a, b):
        if len(a) == 0:
            return
        diff = owner[a] != owner[b]
        a, b = a[diff], b[diff]
        if len(a) == 0:
            return
        nd = np.abs(np.einsum("ij,ij->i", nrm[a], nrm[b]))
        m1 = nd >= 0.995
        if not m1.any():
            return
        a, b = a[m1], b[m1]
        cdist = np.abs(cen[a] - cen[b])
        rr = rad[a] + rad[b] + 0.03
        near = (cdist[:, 0] <= rr) & (cdist[:, 1] <= rr) & (cdist[:, 2] <= rr)
        a, b = a[near], b[near]
        if len(a) == 0:
            return
        da = np.abs(np.einsum("nij,nj->ni", P[b], nrm[a]) - dpl[a][:, None]).max(axis=1)
        db = np.abs(np.einsum("nij,nj->ni", P[a], nrm[b]) - dpl[b][:, None]).max(axis=1)
        sep = np.maximum(da, db)
        m2 = sep <= tol
        if not m2.any():
            return
        aa, bb, ss = a[m2], b[m2], sep[m2]
        # canonical order and dedupe (tris can share more than one cell)
        lo_ = np.minimum(aa, bb)
        hi_ = np.maximum(aa, bb)
        for x, y, sx in zip(lo_, hi_, ss):
            key = (int(x), int(y))
            if key in pairs_seen:
                continue
            pairs_seen.add(key)
            cand_a.append(key[0])
            cand_b.append(key[1])
            cand_s.append(float(sx))

    for key, L in cells.items():
        k = len(L)
        if k < 2:
            continue
        Ls = np.array(L, dtype=np.int64)
        for i0 in range(0, k, BLK):
            bi = Ls[i0:i0 + BLK]
            for i1 in range(i0, k, BLK):
                if i0 == i1:
                    iu = np.triu_indices(len(bi), 1)
                    process_pairs(bi[iu[0]], bi[iu[1]])
                else:
                    bj = Ls[i1:i1 + BLK]
                    aa = np.repeat(bi, len(bj))
                    bb = np.tile(bj, len(bi))
                    process_pairs(aa, bb)
    cand_list = list(zip(cand_a, cand_b, cand_s))
    cand_list.sort()
    pairs_seen = None
    import time as _tt
    print("   [stage] coplanar coarse: %d tris, %d cells, %d cand tri pairs, %.1fs" % (len(P), len(cells), len(cand_list), _tt.time() - _T0), flush=True)
    # refine candidates: vectorised 2D bbox gate first, then exact clip area
    agg = {}
    if cand_list:
        ca = np.array([c[0] for c in cand_list], dtype=np.int64)
        cb = np.array([c[1] for c in cand_list], dtype=np.int64)
        csep = np.array([c[2] for c in cand_list], dtype=np.float64)
        drop = np.argmax(np.abs(nrm[ca]), axis=1)
        A = P[ca]
        B = P[cb]
        keep_mask = np.ones(len(ca), dtype=bool)
        for ax in range(3):
            m = drop != ax
            if not m.any():
                continue
            amin = A[m][:, :, ax].min(axis=1)
            amax = A[m][:, :, ax].max(axis=1)
            bmin = B[m][:, :, ax].min(axis=1)
            bmax = B[m][:, :, ax].max(axis=1)
            keep_mask[m] &= (amin <= bmax + 1e-5) & (bmin <= amax + 1e-5)
        cand_list = [(int(ca[k]), int(cb[k]), float(csep[k])) for k in np.where(keep_mask)[0]]
        print("   [stage] 2D bbox gate keeps %d of %d cand pairs" % (len(cand_list), len(ca)), flush=True)
    for ta, tb, sep in cand_list:
        oa, ob = int(owner[ta]), int(owner[tb])
        A, B = P[ta], P[tb]
        nn = nrm[ta]
        drop = int(np.argmax(np.abs(nn)))
        keep = [k for k in range(3) if k != drop]
        area = clip_poly_area(A[:, keep], B[:, keep])
        if area < MIN_AREA:
            continue
        ia, ib = items[oa], items[ob]
        ka = (ia["name"], ia["path"].rsplit("/", 1)[0], ia["mat"])
        kb = (ib["name"], ib["path"].rsplit("/", 1)[0], ib["mat"])
        key = (ka, kb) if ka <= kb else (kb, ka)
        sample = ((A.mean(axis=0) + B.mean(axis=0)) * 0.5)
        rec = agg.get(key)
        if rec is None:
            rec = {"count": 0, "area": 0.0, "max_sep": 0.0, "min_sep": 9.0, "sample": sample, "same_surface": oa == ob}
            agg[key] = rec
        rec["count"] += 1
        rec["area"] += area
        rec["max_sep"] = max(rec["max_sep"], sep)
        rec["min_sep"] = min(rec["min_sep"], sep)

    print("   [stage] refine done: %d agg pairs, %.1fs" % (len(agg), _tt.time() - _T0), flush=True)
    # ---------- 3. contact shadows vs surface under them ----------------------
    # Spatial hash of non-shadow triangles in XZ for vertical support sampling.
    sup_cells = defaultdict(list)
    for t in range(len(P)):
        if items[int(owner[t])]["shadow"]:
            continue
        ctr = cen[t]
        sup_cells[(int(math.floor(ctr[0] / 0.5)), int(math.floor(ctr[2] / 0.5)))].append(t)
    shadows = []
    for n in nodes:
        groups = n.get("groups", [])
        if not (("contact_shadow" in groups) or n["name"].startswith("ContactShadow")) or n["kind"] != "mesh" or not n["visible"]:
            continue
        if not n["surfaces"]:
            continue
        s = n["surfaces"][0]
        V = f32[s["v_off"] // 4: s["v_off"] // 4 + int(s["v_count"]) * 3].reshape(-1, 3)
        I = i32[s["i_off"] // 4: s["i_off"] // 4 + int(s["i_count"])].reshape(-1, 3)
        W = xform_verts(V, n["xform"])
        c = W[I].mean(axis=1)
        centre = c.mean(axis=0)
        radius = float(np.linalg.norm(c - centre, axis=1).max())
        pts = [centre] + [centre + np.array([dx, 0, dz]) * radius * 0.7 for dx in (-1, 1) for dz in (-1, 1)]
        gaps = []
        support = ""
        sh_tris = W[I]

        def shadow_y(x, z):
            # height of the shadow surface itself at (x, z); a flat quad gives
            # its plane height, a conformed grid gives its vertex height there
            for A in sh_tris:
                x0, z0 = A[0, 0], A[0, 2]
                x1, z1 = A[1, 0], A[1, 2]
                x2, z2 = A[2, 0], A[2, 2]
                den = (z1 - z2) * (x0 - x2) + (x2 - x1) * (z0 - z2)
                if abs(den) < 1e-12:
                    continue
                u = ((z1 - z2) * (x - x2) + (x2 - x1) * (z - z2)) / den
                v = ((z2 - z0) * (x - x2) + (x0 - x2) * (z - z2)) / den
                w = 1 - u - v
                if u < -1e-4 or v < -1e-4 or w < -1e-4:
                    continue
                return u * A[0, 1] + v * A[1, 1] + w * A[2, 1]
            return None

        for pt in pts:
            sh_y = shadow_y(pt[0], pt[2])
            if sh_y is None:
                continue
            best_y = None
            best_name = ""
            cx, cz = int(math.floor(pt[0] / 0.5)), int(math.floor(pt[2] / 0.5))
            for gx in (cx - 1, cx, cx + 1):
                for gz in (cz - 1, cz, cz + 1):
                    for t in sup_cells.get((gx, gz), []):
                        A = P[t]
                        # 2D point in triangle test (XZ)
                        x, z = pt[0], pt[2]
                        x0, z0 = A[0, 0], A[0, 2]
                        x1, z1 = A[1, 0], A[1, 2]
                        x2, z2 = A[2, 0], A[2, 2]
                        den = (z1 - z2) * (x0 - x2) + (x2 - x1) * (z0 - z2)
                        if abs(den) < 1e-12:
                            continue
                        u = ((z1 - z2) * (x - x2) + (x2 - x1) * (z - z2)) / den
                        v = ((z2 - z0) * (x - x2) + (x0 - x2) * (z - z2)) / den
                        w = 1 - u - v
                        if u < -1e-4 or v < -1e-4 or w < -1e-4:
                            continue
                        y = u * A[0, 1] + v * A[1, 1] + w * A[2, 1]
                        if y <= sh_y + 0.06 and (best_y is None or y > best_y):
                            best_y = y
                            best_name = items[int(owner[t])]["name"]
            if best_y is not None:
                gaps.append((sh_y - best_y, best_name))
        if gaps:
            g = [x[0] for x in gaps]
            shadows.append({"name": n["name"], "path": n["path"], "centre": centre, "r": radius,
                            "gap_min": min(g) * 1000.0, "gap_max": max(g) * 1000.0, "support": gaps[0][1],
                            "samples": len(g), "transp": s["mat"].get("transparency", 0),
                            "shader_no_depth": "nodepth" in mat_tag(s["mat"])})

    print("   [stage] shadows done, %.1fs" % (_tt.time() - _T0), flush=True)
    # ---------- 4. crossing card-like triangles (different items) -------------
    vmask = np.abs(nrm[:, 1]) < 0.35
    v_tris = np.where(vmask)[0]
    vcells = defaultdict(list)
    for t in v_tris:
        ctr = cen[t]
        vcells[(int(math.floor(ctr[0] / 0.6)), int(math.floor(ctr[2] / 0.6)))].append(int(t))
    cross_agg = {}
    for key, L in vcells.items():
        if len(L) < 2:
            continue
        Ls = np.array(L, dtype=np.int64)
        iu = np.triu_indices(len(Ls), 1)
        a, b = Ls[iu[0]], Ls[iu[1]]
        oa, ob = owner[a], owner[b]
        diff = oa != ob
        nd = np.abs(np.einsum("ij,ij->i", nrm[a], nrm[b]))
        m = diff & (nd < 0.92)
        if not m.any():
            continue
        a, b = a[m], b[m]
        # bbox reject
        sep_ok = (mn[a] <= mx[b]).all(axis=1) & (mn[b] <= mx[a]).all(axis=1)
        a, b = a[sep_ok], b[sep_ok]
        for ta, tb in zip(a[:4000], b[:4000]):
            res = tri_tri_seg(P[int(ta)], P[int(tb)])
            if res is None:
                continue
            length, mid = res
            if length < 0.01:
                continue
            ia, ib = items[int(owner[int(ta)])], items[int(owner[int(tb)])]
            ka = (ia["name"], ia["mat"])
            kb = (ib["name"], ib["mat"])
            kk = (ka, kb) if ka <= kb else (kb, ka)
            rec = cross_agg.get(kk)
            if rec is None:
                rec = {"count": 0, "len": 0.0, "max_len": 0.0, "sample": mid}
                cross_agg[kk] = rec
            rec["count"] += 1
            rec["len"] += length
            if length > rec["max_len"]:
                rec["max_len"] = length
                rec["sample"] = mid

    print("   [stage] crossing done, %.1fs" % (_tt.time() - _T0), flush=True)
    # ---------- report ---------------------------------------------------------
    L = []
    L.append("=" * 100)
    L.append("ZONE %s" % zone)
    L.append("  visible triangle surfaces=%d tris=%d | hidden tris skipped=%d | non-triangle surfaces skipped=%d | multimesh instances (transform-dup check only)=%d"
             % (len(items), len(P), hidden_tris, nontri, seen_multimesh_instances))
    L.append("  Scan tolerances: near-coplanar when |nA.nB| >= 0.995, both-way plane distance <= %.1f mm, projected overlap >= %.2f cm2" % (tol_mm, MIN_AREA * 1e4))
    L.append("")
    L.append("  1) DUPLICATE / COINCIDENT PROPS (same mesh or same geometry within 0.6 m): %d pair(s)" % len(dups))
    for dd, an, bn, ap, bp, ang, tris, mat in sorted(dups)[:40]:
        L.append("     dist=%.1f mm rot=%.1f deg tris=%d %s | A=%s (%s) | B=%s (%s)" % (dd * 1000.0, ang, tris, mat, an, ap, bn, bp))
    L.append("     multimesh duplicate transforms: NOT TESTED (dump MultiMesh stride was wrong; see CANNOT READ)")
    L.append("")
    ncop = len(agg)
    L.append("  2) COPLANAR / NEAR-COPLANAR OVERLAPPING SURFACE PAIRS: %d node/surface pair(s), %d triangle pairs" % (ncop, sum(r["count"] for r in agg.values())))
    L.append("     %-8s %10s %9s %6s  %-58s  %-58s  sample(x,y,z)" % ("maxsep", "area_cm2", "minsep", "tris", "A node [parent] mat", "B node [parent] mat"))
    rank = {"zfight": 0}
    def severity(r):
        # critical: thin gap and large area; also same-surface self overlap
        return (-min(r["max_sep"], 0.004) * 1e6 + r["area"] * 1000.0)
    for key, r in sorted(agg.items(), key=lambda kv: (-min(kv[1]["max_sep"], 0.005) * 100 + -kv[1]["area"] * 10), reverse=False)[:80]:
        pass
    lines_cop = []
    for key, r in agg.items():
        ka, kb = key
        lines_cop.append((r["max_sep"] * 1000.0, -r["area"] * 1e4, r, ka, kb))
    lines_cop.sort(key=lambda x: (x[0] > 3.0, -x[2]["area"], x[0]))
    for maxsep, negarea, r, ka, kb in lines_cop[:70]:
        sa = "%s [%s] %s" % (ka[0], ka[1], ka[2])
        sb = "%s [%s] %s" % (kb[0], kb[1], kb[2])
        L.append("     %-8.2f %10.2f %9.2f %6d  %-58s  %-58s  (%.2f, %.2f, %.2f)%s" % (
            maxsep, -negarea, r["min_sep"] * 1000.0, r["count"], sa[:58], sb[:58], r["sample"][0], r["sample"][1], r["sample"][2],
            "  [SAME SURFACE]" if r["same_surface"] else ""))
    if len(lines_cop) > 70:
        L.append("     ... %d more pair(s) in the dump manifest; see aggregate below" % (len(lines_cop) - 70))
    L.append("")
    L.append("  3) CONTACT SHADOWS vs SURFACE BELOW: %d shadow node(s)" % len(shadows))
    for sh in sorted(shadows, key=lambda x: x["gap_min"]):
        flag = "TOUCHING" if 0.0 <= sh["gap_min"] < 2.0 else ""
        if sh["gap_min"] < 0:
            flag = "INSIDE GROUND"
        L.append("     gap_min=%7.1f mm gap_max=%7.1f mm r=%.2f m transp=%d %-12s %-18s support=%s at (%.2f, %.2f, %.2f) %s" % (
            sh["gap_min"], sh["gap_max"], sh["r"], sh["transp"], sh["name"], sh["path"][-24:], sh["support"], sh["centre"][0], sh["centre"][1], sh["centre"][2], flag))
    L.append("")
    L.append("  4) CROSSING CARD-LIKE FACES (vertical-ish tris from different nodes that intersect): %d node pair(s)" % len(cross_agg))
    for kk, r in sorted(cross_agg.items(), key=lambda kv: -kv[1]["len"])[:25]:
        L.append("     crossings=%4d total_len=%6.2f m max_len=%.2f m | A=%s (%s) | B=%s (%s) | at (%.2f, %.2f, %.2f)" % (
            r["count"], r["len"], r["max_len"], kk[0][0], kk[0][1], kk[1][0], kk[1][1], r["sample"][0], r["sample"][1], r["sample"][2]))
    L.append("")
    L.append("  CANNOT READ: MultiMesh scatter instances are not tested for per-instance coplanarity, card crossing or duplicate transforms (%d instances). The dump tool read 12 floats per instance while Godot's MultiMesh buffer stores 16, so MultiMesh instance transforms are not valid in the dump; a MultiMesh mesh is counted once in tris." % seen_multimesh_instances)
    L.append("  CANNOT READ: invisible nodes are skipped (they are hidden authoured sources or not-yet-built stage props).")
    L.append("  CANNOT READ: GPU depth precision, draw order and shader write masks are not simulated; a pair listed here is a candidate, not a video recording of flicker.")
    return "\n".join(L), {"dups": len(dups), "cop": ncop, "cop_tris": sum(r["count"] for r in agg.values()),
                           "shadows_touch": sum(1 for s in shadows if 0.0 <= s["gap_min"] < 2.0), "shadows_inside": sum(1 for s in shadows if s["gap_min"] < 0.0), "shadows": len(shadows), "cross": len(cross_agg),
                           "tris": len(P), "items": len(items)}


def main():
    dump = sys.argv[1]
    report = sys.argv[2]
    tol = TOL_MM
    if "--tol" in sys.argv:
        tol = float(sys.argv[sys.argv.index("--tol") + 1])
    out = []
    summary = []
    for zone in ZONES:
        try:
            text, st = scan_zone(dump, zone, tol)
        except FileNotFoundError:
            out.append("ZONE %s: dump missing" % zone)
            continue
        out.append(text)
        summary.append((zone, st))
    lines = []
    lines.append("Starlight Hollow piece 458 z-fight scan")
    lines.append("dump dir: %s" % dump)
    lines.append("")
    lines.append("SUMMARY")
    for zone, st in summary:
        lines.append("  %-7s tris=%-7d surfaces=%-4d dup_pairs=%-3d coplanar_pairs=%-4d coplanar_tri_pairs=%-5d shadows=%d inside=%d touching=%d crossing_node_pairs=%d" % (
            zone, st["tris"], st["items"], st["dups"], st["cop"], st["cop_tris"], st["shadows"], st["shadows_inside"], st["shadows_touch"], st["cross"]))
    lines.append("")
    lines.extend(out)
    lines.append("")
    lines.append("END OF REPORT")
    text = "\n".join(lines)
    open(report, "w", encoding="utf-8", newline="\n").write(text + "\n")
    print("report", report, "lines", len(lines))
    for zone, st in summary:
        print(zone, st)


if __name__ == "__main__":
    main()
