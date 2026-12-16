param([string]$Dir)
Add-Type -AssemblyName System.Drawing
$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Aud359Band {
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
  public static string Report(string cur, string hid, string old, string nofog, string expo, string oldnofog, string oldexpo, int thr) {
    int w,h,sc,sh,so,sn,se,son,soe;
    byte[] pc=Load(cur,out w,out h,out sc); byte[] ph=Load(hid,out w,out h,out sh); byte[] po=Load(old,out w,out h,out so);
    byte[] pn=Load(nofog,out w,out h,out sn); byte[] pe=Load(expo,out w,out h,out se);
    byte[] pon=Load(oldnofog,out w,out h,out son); byte[] poe=Load(oldexpo,out w,out h,out soe);
    int miny=h, maxy=-1;
    for(int y=0;y<h;y++){int row=y*sc; for(int x=0;x<w;x++){int i=row+x*4; if(Diff(pc,ph,i)>thr){ if(y<miny)miny=y; if(y>maxy)maxy=y; }}}
    if(maxy<0) return "sea_mask=0";
    int span=Math.Max(1,maxy-miny+1);
    int[] n=new int[3];
    double[] cr=new double[3],cg=new double[3],cb=new double[3];
    double[] or_=new double[3],og=new double[3],ob=new double[3];
    double[] nr=new double[3],ng=new double[3],nb=new double[3];
    double[] er=new double[3],eg=new double[3],eb=new double[3];
    double[] onr=new double[3],ong=new double[3],onb=new double[3];
    double[] oer=new double[3],oeg=new double[3],oeb=new double[3];
    int[] cnf=new int[3], cex=new int[3], onf=new int[3], oex=new int[3];
    double[] dnf=new double[3], dex=new double[3], odnf=new double[3], odex=new double[3];
    for(int y=0;y<h;y++){int row=y*sc; for(int x=0;x<w;x++){int i=row+x*4; if(Diff(pc,ph,i)<=thr) continue;
      int b=(int)Math.Floor((double)(y-miny)/span*3.0); if(b<0)b=0; if(b>2)b=2;
      n[b]++; cr[b]+=pc[i+2]; cg[b]+=pc[i+1]; cb[b]+=pc[i];
      or_[b]+=po[i+2]; og[b]+=po[i+1]; ob[b]+=po[i];
      nr[b]+=pn[i+2]; ng[b]+=pn[i+1]; nb[b]+=pn[i];
      er[b]+=pe[i+2]; eg[b]+=pe[i+1]; eb[b]+=pe[i];
      onr[b]+=pon[i+2]; ong[b]+=pon[i+1]; onb[b]+=pon[i];
      oer[b]+=poe[i+2]; oeg[b]+=poe[i+1]; oeb[b]+=poe[i];
      int d1=Diff(pc,pn,i); if(d1>thr){cnf[b]++; dnf[b]+=d1;}
      int d2=Diff(pc,pe,i); if(d2>thr){cex[b]++; dex[b]+=d2;}
      int d3=Diff(po,pon,i); if(d3>thr){onf[b]++; odnf[b]+=d3;}
      int d4=Diff(po,poe,i); if(d4>thr){oex[b]++; odex[b]+=d4;}
    }}
    string s="";
    for(int b=2;b>=0;b--){
      string name=b==2?"near":(b==1?"mid":"far");
      s += String.Format("  band_{0} n={1} curRGB={2:F1},{3:F1},{4:F1} oldRGB={5:F1},{6:F1},{7:F1} | cur_nofog={8} ({9:F1}%) d={10:F1} old_nofog={11} ({12:F1}%) d={13:F1} | cur_expo={14} ({15:F1}%) d={16:F1} old_expo={17} ({18:F1}%) d={19:F1}\n",
        name, n[b], n[b]>0?cr[b]/n[b]:0, n[b]>0?cg[b]/n[b]:0, n[b]>0?cb[b]/n[b]:0,
        n[b]>0?or_[b]/n[b]:0, n[b]>0?og[b]/n[b]:0, n[b]>0?ob[b]/n[b]:0,
        cnf[b], n[b]>0?100.0*cnf[b]/n[b]:0, cnf[b]>0?dnf[b]/cnf[b]/3.0:0,
        onf[b], n[b]>0?100.0*onf[b]/n[b]:0, onf[b]>0?odnf[b]/onf[b]/3.0:0,
        cex[b], n[b]>0?100.0*cex[b]/n[b]:0, cex[b]>0?dex[b]/cex[b]/3.0:0,
        oex[b], n[b]>0?100.0*oex[b]/n[b]:0, oex[b]>0?odex[b]/oex[b]/3.0:0);
    }
    return s.TrimEnd();
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
foreach ($s in @('shore','strand-east','strand-west')) {
  Write-Output ("== " + $s)
  $p = { param($n) Join-Path $Dir ($s + '-' + $n + '.png') }
  Write-Output ([Aud359Band]::Report((& $p 'current1'), (& $p 'hidden'), (& $p 'old356'), (& $p 'nofog'), (& $p 'expo150'), (& $p 'old356-nofog'), (& $p 'old356-expo150'), 24))
}
