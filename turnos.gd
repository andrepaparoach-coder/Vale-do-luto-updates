extends RefCounted
const NOMES=["Guerreiro","Caçadora","Mago","Carniçal","Fera"]
const PODER=["Ruptura","Flecha dupla","Lança de gelo"]
const MAXIMO=[110,85,76,143,96]
var hp=MAXIMO.duplicate()
var mp=[20,20,20]
var guarda=[false,false,false]
var pocoes=2
var rodada=1
var fila=[0,1,2,3,4]
func vez():
 return fila[0] if not fila.is_empty() else -1
func fim():
 if hp[3]+hp[4]==0: return 1
 if hp[0]+hp[1]+hp[2]==0: return -1
 return 0
func agir(tipo,alvo):
 var i=vez()
 if fim() or tipo<0 or tipo>3: return {}
 if i>=3 and tipo!=0: return {}
 if tipo<2 and (alvo<0 or alvo>=5 or hp[alvo]<=0 or (i<3)==(alvo<3)): return {}
 if tipo==1 and mp[i]<10: return {}
 if tipo==3 and (pocoes==0 or hp[i]==MAXIMO[i]): return {}
 var dano=[22,18,16,27,21][i]
 if i<3: guarda[i]=tipo==2
 match tipo:
  1:
   dano=[37,42,56][i]
   mp[i]-=10
  2:
   alvo=i
   dano=0
   mp[i]=mini(20,mp[i]+5)
  3:
   alvo=i
   dano=-mini(45,MAXIMO[i]-hp[i])
   pocoes-=1
 if i>=3 and guarda[alvo]: dano=ceili(dano*0.25)
 hp[alvo]=maxi(0,hp[alvo]-dano)
 fila.pop_front()
 if hp[alvo]==0: fila.erase(alvo)
 if fila.is_empty() and not fim():
  rodada+=1
  for k in 5:
   if hp[k]>0: fila.append(k)
 return {"dano":dano,"alvo":alvo,"gelo":i==2 and tipo==1}
