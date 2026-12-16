param([string]$Dir, [int]$Threshold = 24)
Add-Type -AssemblyName System.Drawing
$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Aud359Pix {
  static byte[] Load(string path, out int w, out int h, out int stride) {
    using (Bitmap b0 = new Bitmap(path))
    using (Bitmap b = new Bitmap(b0.Width, b0.Height, PixelFormat.Format32bppArgb)) {
      using (Graphics g = Graphics.FromImage(b)) g.DrawImageUnscaled(b0, 0, 0);
      w = b.Width; h = b.Height;
      BitmapData d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      stride = d.Stride;
      byte[] px = new byte[Math.Abs(stride) * h];
      Marshal.Copy(d.Scan0, px, 0, px.Length);
      b.UnlockBits(d);
      return px;
    }
  }
  static int Diff(byte[] a, byte[] b, int i) {
    return Math.Abs(a[i]-b[i]) + Math.Abs(a[i+1]-b[i+1]) + Math.Abs(a[i+2]-b[i+2]);
  }
  public static string Compare(string pa, string pb, int thr) {
    int w,h,sa,sb; byte[] a=Load(pa,out w,out h,out sa); byte[] b=Load(pb,out w,out h,out sb);
    int n=0,minx=w,miny=h,maxx=-1,maxy=-1; double sum=0;
    for(int y=0;y<h;y++){int row=y*sa; for(int x=0;x<w;x++){int i=row+x*4; int d=Diff(a,b,i); if(d>thr){n++; sum+=d; if(x<minx)minx=x; if(x>maxx)maxx=x; if(y<miny)miny=y; if(y>maxy)maxy=y;}}}
    return String.Format("changed={0} ({1:F2}%) bbox={2},{3}..{4},{5} mean_abs_delta={6:F1}", n, 100.0*n/(w*h), minx, miny, maxx, maxy, n>0?sum/n/3.0:0);
  }
  public static string SeaReport(string cur, string hid, string old, string cur2, string nofog, string expo, int thr) {
    int w,h,sc,sh,so,s2,sn,se; byte[] pc=Load(cur,out w,out h,out sc); byte[] ph=Load(hid,out w,out h,out sh); byte[] po=Load(old,out w,out h,out so); byte[] p2=Load(cur2,out w,out h,out s2);
    byte[] pn = nofog!=null && nofog!="" ? Load(nofog,out w,out h,out sn) : null;
    byte[] pe = expo!=null && expo!="" ? Load(expo,out w,out h,out se) : null;
    // mask = pixels that change when sea is hidden (current vs hidden > thr)
    int mask=0,minx=w,miny=h,maxx=-1,maxy=-1;
    for(int y=0;y<h;y++){int row=y*sc; for(int x=0;x<w;x++){int i=row+x*4; if(Diff(pc,ph,i)>thr){mask++; if(x<minx)minx=x; if(x>maxx)maxx=x; if(y<miny)miny=y; if(y>maxy)maxy=y;}}}
    if(mask==0) return "sea_mask=0 (no sea pixels visible)";
    double cr=0,cg=0,cb=0, or_=0,og=0,ob=0, nr=0,ng=0,nb=0, er=0,eg=0,eb=0;
    int chOld=0,chFog=0,chExpo=0; double dOld=0,dFog=0,dExpo=0;
    int[] bcnt=new int[3]; double[] bvr=new double[3], bvg=new double[3], bvb=new double[3];
    int foam=0, shallow=0, deep=0;
    int span=Math.Max(1, maxy-miny+1);
    for(int y=0;y<h;y++){int row=y*sc; for(int x=0;x<w;x++){int i=row+x*4; if(Diff(pc,ph,i)<=thr) continue;
      byte B=pc[i],G=pc[i+1],R=pc[i+2];
      cr+=R; cg+=G; cb+=B;
      or_+=po[i+2]; og+=po[i+1]; ob+=po[i];
      if(pn!=null){nr+=pn[i+2]; ng+=pn[i+1]; nb+=pn[i]; int df=Diff(pc,pn,i); if(df>thr){chFog++; dFog+=df;}}
      if(pe!=null){er+=pe[i+2]; eg+=pe[i+1]; eb+=pe[i]; int de=Diff(pc,pe,i); if(de>thr){chExpo++; dExpo+=de;}}
      int dol=Diff(pc,po,i); if(dol>thr){chOld++; dOld+=dol;}
      int b=(int)Math.Floor((double)(y-miny)/span*3.0); if(b<0)b=0; if(b>2)b=2;
      bcnt[b]++; bvr[b]+=R; bvg[b]+=G; bvb[b]+=B;
      if(R>=130 && G>=180 && B>=165 && Math.Abs((int)G-(int)B)<=55) foam++;
      else if(G>=120 && B>=110 && R<=G-25) shallow++;
      if(B>G && G>R && B>=100 && R<=110) deep++;
    }}
    string s = String.Format("sea_mask={0} ({1:F2}%) bbox={2},{3}..{4},{5} | meanRGB cur={6:F1},{7:F1},{8:F1} old356={9:F1},{10:F1},{11:F1} nofog={12:F1},{13:F1},{14:F1} expo150={15:F1},{16:F1},{17:F1}", mask, 100.0*mask/(w*h), minx,miny,maxx,maxy, cr/mask,cg/mask,cb/mask, or_/mask,og/mask,ob/mask, nr/Math.Max(1,mask),ng/Math.Max(1,mask),nb/Math.Max(1,mask), er/Math.Max(1,mask),eg/Math.Max(1,mask),eb/Math.Max(1,mask));
    s += String.Format(" | cur_vs_old356 changed={0} ({1:F1}%) mean_abs={2:F1} | cur_vs_nofog changed={3} ({4:F1}%) mean_abs={5:F1} | cur_vs_expo150 changed={6} ({7:F1}%) mean_abs={8:F1}", chOld, 100.0*chOld/mask, chOld>0?dOld/chOld/3.0:0, chFog, 100.0*chFog/mask, chFog>0?dFog/chFog/3.0:0, chExpo, 100.0*chExpo/mask, chExpo>0?dExpo/chExpo/3.0:0);
    for(int b=2;b>=0;b--){ // bottom (near shore) first
      s += String.Format(" | band_{0} n={1} RGB={2:F1},{3:F1},{4:F1}", b==2?"near":(b==1?"mid":"far"), bcnt[b], bcnt[b]>0?bvr[b]/bcnt[b]:0, bcnt[b]>0?bvg[b]/bcnt[b]:0, bcnt[b]>0?bvb[b]/bcnt[b]:0);
    }
    s += String.Format(" | classes foam={0} shallow={1} deep={2}", foam, shallow, deep);
    return s;
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
$shots = @("arrival","harbour","shore","strand-east","strand-west")
foreach ($s in $shots) {
  $cur1 = Join-Path $Dir ($s + "-current1.png")
  $cur2 = Join-Path $Dir ($s + "-current2.png")
  $hid = Join-Path $Dir ($s + "-hidden.png")
  $old = Join-Path $Dir ($s + "-old356.png")
  if (-not (Test-Path $cur1)) { Write-Output ("MISSING " + $cur1); continue }
  Write-Output ("== " + $s)
  Write-Output ("  animation_baseline cur1_vs_cur2: " + [Aud359Pix]::Compare($cur1,$cur2,$Threshold))
  Write-Output ("  hide_sea cur1_vs_hidden: " + [Aud359Pix]::Compare($cur1,$hid,$Threshold))
  Write-Output ("  shader_look cur1_vs_old356: " + [Aud359Pix]::Compare($cur1,$old,$Threshold))
  if ($s -eq "shore" -or $s -eq "strand-east" -or $s -eq "strand-west") {
    $nofog = Join-Path $Dir ($s + "-nofog.png")
    $expo = Join-Path $Dir ($s + "-expo150.png")
    Write-Output ("  " + [Aud359Pix]::SeaReport($cur1,$hid,$old,$cur2,$nofog,$expo,$Threshold))
  }
}
