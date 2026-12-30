extends Node3D
# Contornos em coordenadas das pinturas fornecidas. Cada vértice mantém a UV da prancha.
const FORMAS=[
"159,830 161,796 174,770 178,704 135,738 126,708 95,759 85,722 116,444 119,282 105,218 121,175 164,145 236,132 235,92 249,67 283,48 319,58 342,79 333,110 339,127 326,157 362,174 399,218 421,301 430,350 411,374 379,377 367,418 352,787 343,804 333,774 337,660 313,535 298,570 255,731 247,779 276,805 277,828 235,833|360,541 396,584 416,729 448,760 450,779 377,781 356,757",
"620,831 624,802 638,769 642,665 630,635 666,489 646,464 645,431 589,392 516,343 591,382 647,414 662,338 696,241 627,142 663,152 680,177 721,210 747,169 735,135 748,96 782,82 759,64 792,53 813,73 845,89 857,121 834,144 823,182 852,187 869,210 879,315 945,430 982,494 924,460 968,540 885,506 893,628 874,650 891,746 939,776 939,791 845,797 823,770 823,689 806,624 774,517 726,631 691,786 712,814 707,831",
"1125,794 1099,331 1071,317 1067,268 1094,251 1086,131 1067,82 1084,46 1103,82 1095,122 1104,245 1121,255 1140,278 1155,236 1195,179 1227,165 1210,113 1221,79 1253,64 1298,77 1316,102 1312,157 1383,189 1400,242 1452,624 1427,603 1426,651 1388,600 1385,715 1363,709 1365,767 1392,798 1389,816 1302,814 1286,769 1255,758 1241,717 1211,753 1209,806 1138,806 1138,788 1174,755 1152,743 1178,515 1200,342 1157,372 1119,353 1136,794",
"1227,590 1247,556 1250,515 1262,491 1244,473 1200,512 1171,548 1156,532 1162,507 1184,512 1232,463 1256,402 1274,398 1266,369 1280,345 1306,345 1315,370 1312,394 1348,397 1363,418 1350,464 1343,493 1355,521 1342,560 1359,585 1356,597 1321,594 1315,568 1320,525 1299,495 1274,528 1262,584 1251,594",
"1053,517 1054,496 1077,479 1083,459 1091,473 1125,456 1158,464 1173,486 1174,512 1159,538 1162,552 1144,551 1144,538 1151,512 1134,510 1119,540 1120,556 1098,557 1106,535 1101,512 1083,539 1080,550 1064,550 1072,535 1080,508 1067,522"
]
var figura=MeshInstance3D.new()
var altura
var lado=1
var frente=1
var golpe=0.
var dor=0.
var passo=0.
var mat=ShaderMaterial.new()
func montar(i):
 frente=-1 if i==2 else 1
 altura=[1.9,1.82,1.9,1.93,1.05][i]
 var textura=preload("res://arte/herois.webp") if i<3 else preload("res://arte/invasores.webp")
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var base=[833,831,816,597,557][i]
 var centro=[269,775,1247,1297,1115][i]
 var escala=altura/[785,778,770,252,101][i]
 for parte in FORMAS[i].split("|"):
  var pontos=PackedVector2Array()
  for par in parte.split(" "):
   var p=par.split_floats(",")
   pontos.append(Vector2(p[0],p[1]))
  var ids=Geometry2D.triangulate_polygon(pontos)
  assert(ids.size()>0)
  for j in ids:
   var a=pontos[j]
   st.set_uv(a/textura.get_size())
   st.add_vertex(Vector3((a.x-centro)*escala,(base-a.y)*escala,0))
 figura.mesh=st.commit()
 mat.shader=preload("res://tecido.gdshader")
 mat.set_shader_parameter("atlas",textura)
 figura.material_override=mat
 figura.cast_shadow=0
 add_child(figura)
 var sombra=MeshInstance3D.new()
 var plano=PlaneMesh.new()
 plano.size=Vector2(1.68,1.02)
 sombra.mesh=plano
 sombra.position.y=.031
 sombra.cast_shadow=0
 var m=ShaderMaterial.new()
 m.shader=preload("res://sombra.gdshader")
 sombra.material_override=m
 add_child(sombra)
func animar(cam,t,andando):
 figura.basis=cam.global_basis
 passo=move_toward(passo,1. if andando else 0.,.16)
 figura.scale=Vector3(lado*frente,1.+sin(t*2.85)*.009,1.)
 figura.rotate_object_local(Vector3.BACK,frente*(-golpe*.25+dor*.22))
 figura.position.y=passo*abs(sin(t*9.))*.084
 mat.set_shader_parameter("passo",passo)
 mat.set_shader_parameter("dor",dor)
