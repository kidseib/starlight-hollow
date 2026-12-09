# The lantern's children, tested at the defective frame

Probe: `godot/tools/qa/qa_lantern_children.gd`, run at the spawn with the camera placed at eye height and aimed at (-5, -1, 21), the same as `meadow-01-spawn`. It hides one child of `StarlightLanternSky` at a time and reads the near-ground region (0.20, 0.88, 0.60, 0.10).

```
CHILD baseline ground=0.228 at=(0.0, -1.0, 30.0) children=28 rects=ground(0.20,0.88,0.60,0.10) middle(0.20,0.40,0.60,0.10)
CHILD index=1 name=@MeshInstance3D@1855 class=MeshInstance3D size=8.7 x 11.5 x 8.7 ground=0.228 fall=+0.000
CHILD index=13 name=@MeshInstance3D@1867 class=MeshInstance3D size=9.8 x 0.2 x 9.8 ground=0.228 fall=+0.000
CHILD index=0 name=NextReturnLanterns class=Node3D size=51.2 x 8.8 x 12.8 ground=0.228 fall=+0.000
CHILD index=2 name=@MeshInstance3D@1856 class=MeshInstance3D size=3.9 x 0.7 x 4.0 ground=0.228 fall=+0.000
CHILD index=3 name=@MeshInstance3D@1857 class=MeshInstance3D size=0.2 x 1.4 x 0.2 ground=0.228 fall=+0.000
CHILD index=4 name=@MeshInstance3D@1858 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=5 name=@MeshInstance3D@1859 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=6 name=@MeshInstance3D@1860 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=7 name=@MeshInstance3D@1861 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=8 name=@MeshInstance3D@1862 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=9 name=@MeshInstance3D@1863 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=10 name=@MeshInstance3D@1864 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=11 name=@MeshInstance3D@1865 class=MeshInstance3D size=0.2 x 11.6 x 0.2 ground=0.228 fall=+0.000
CHILD index=12 name=@MeshInstance3D@1866 class=MeshInstance3D size=9.8 x 0.2 x 9.8 ground=0.228 fall=+0.000
CHILD index=14 name=@MeshInstance3D@1868 class=MeshInstance3D size=1.3 x 0.1 x 1.3 ground=0.228 fall=+0.000
CHILD index=15 name=@MeshInstance3D@1869 class=MeshInstance3D size=2.9 x 2.9 x 2.9 ground=0.228 fall=+0.000
CHILD index=16 name=@MeshInstance3D@1870 class=MeshInstance3D size=12.4 x 12.4 x 0.2 ground=0.228 fall=+0.000
CHILD index=17 name=@MeshInstance3D@1871 class=MeshInstance3D size=12.4 x 0.2 x 12.4 ground=0.228 fall=+0.000
CHILD index=18 name=@Sprite3D@1872 class=Sprite3D size=- ground=0.228 fall=+0.000
CHILD index=19 name=@Sprite3D@1873 class=Sprite3D size=- ground=0.228 fall=+0.000
CHILD index=20 name=@MeshInstance3D@1874 class=MeshInstance3D size=1.3 x 0.1 x 1.3 ground=0.228 fall=+0.000
CHILD index=21 name=@MeshInstance3D@1875 class=MeshInstance3D size=0.1 x 9.0 x 0.1 ground=0.228 fall=+0.000
CHILD index=22 name=@MeshInstance3D@1876 class=MeshInstance3D size=5.4 x 42.0 x 5.4 ground=0.228 fall=+0.000
CHILD index=23 name=@MeshInstance3D@1877 class=MeshInstance3D size=3.0 x 36.0 x 3.0 ground=0.228 fall=+0.000
CHILD index=24 name=@MeshInstance3D@1878 class=MeshInstance3D size=2.1 x 15.0 x 2.1 ground=0.228 fall=+0.000
CHILD index=25 name=@OmniLight3D@1879 class=OmniLight3D size=- ground=0.228 fall=+0.000
CHILD index=26 name=@Node3D@1880 class=Node3D size=6.3 x 3.0 x 6.5 ground=0.228 fall=+0.000
CHILD index=27 name=@MeshInstance3D@1888 class=MeshInstance3D size=0.8 x 0.1 x 0.8 ground=0.228 fall=+0.000
CHILD table=C:/Users/error/Documents/StarlightHollow/godot/../docs/qa/141-lantern-children.md
```

**Result: inconclusive.** Every fall is 0.000 and the baseline is 0.228, while the look probe reads 0.852 at the same stand and look point (/tmp/look18.log). The two cameras are not the same picture: the look probe waits on the view veil and 20 drawn frames before its capture, and this probe does not. So the 28-child table does not reproduce the slab, and hiding a child proves nothing about it.
