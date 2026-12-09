const fs=require("fs");
const p="world/meadow_world.gd";
let t=fs.readFileSync(p,"utf8").replace(/\r\n/g,"\n");
t=t.replace('\tdeck.add_child(deck_shape)\n\tadd_child(deck)','''\tdeck.add_child(deck_shape)
\t# The approach colliders are children of the deck body, so they turn with the
\t# bridge. Three treads and an apron a side match the authored steps.
\tfor sx in [-1.0, 1.0]:
\t\tfor i in 3:
\t\t\tvar tread := CollisionShape3D.new()
\t\t\tvar tread_box := BoxShape3D.new()
\t\t\ttread_box.size = Vector3(0.58, 0.18, 3.30)
\t\t\ttread.shape = tread_box
\t\t\ttread.position = Vector3(sx * (4.30 + i * 0.56), -0.06 - i * 0.14, 0)
\t\t\tdeck.add_child(tread)
\t\tvar apron := CollisionShape3D.new()
\t\tvar apron_box := BoxShape3D.new()
\t\tapron_box.size = Vector3(1.30, 0.14, 3.10)
\t\tapron.shape = apron_box
\t\tapron.position = Vector3(sx * 6.05, -0.39, 0)
\t\tdeck.add_child(apron)
\tadd_child(deck)''');
fs.writeFileSync(p,t.replace(/\n/g,"\r\n"));
console.log("step colliders", t.includes("-0.06 - i * 0.14"));
