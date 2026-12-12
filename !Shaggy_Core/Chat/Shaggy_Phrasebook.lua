Shaggy_Module("Translate", function(...)
--[[
	ShaggyTranslate phrasebook (new code by Shaggy): a small offline English <-> Spanish translator.
	No companion program and no internet: word lists, whole phrases and a few grammar rules, all in this file.
	It is rough on purpose - good enough for group-finding, trade and short chat lines; long or unusual
	sentences come out word by word. Words it does not know are left as they are.
	Grammar it knows: articles and adjectives agree with the noun and adjectives move behind it; plurals;
	present, past, "going to", "-ing", can / want to / have to, orders, "not"; me/you/it/us/them; ser / estar.
	Used by Shaggy_Translate.lua (/spanish, /english, /st, and the chat you receive).
	  ShaggyPhrasebook.Translate(text, "en", "es")  ->  translation, unknown words, words
	  ShaggyPhrasebook.Detect(text)                 ->  "en", "es" or nil
	To add words: extend the lists below (english=spanish; ...).
]]
local PB = {}
ShaggyPhrasebook = PB

------------------------------------------------------------------------
-- data (all written for this pack; edit freely).  Format: english=spanish; ...
------------------------------------------------------------------------
-- nouns: gender is guessed from the ending (-a, -ión, -dad = feminine); add :m or :f where that is wrong
local NOUNS = [[
tank=tanque; healer=sanador; pleasure=placer; pace=ritmo; rhythm=ritmo; conversation=conversación; vendor=vendedor; seller=vendedor; trainer=instructor; player=jugador; group=grupo; party=grupo; raid=raid:f; guild=hermandad; dungeon=mazmorra;
instance=instancia; boss=jefe; enemy=enemigo; mob=enemigo; friend=amigo; leader=líder:m; member=miembro;
character=personaje:m; class=clase:f; level=nivel; quest=misión; mission=misión; reward=recompensa; item=objeto;
weapon=arma; sword=espada; shield=escudo; armor=armadura; ring=anillo; trinket=abalorio; gem=gema; gold=oro;
silver=plata; money=dinero; price=precio; bag=bolsa; bank=banco; mail=correo; mount=montura; pet=mascota;
spell=hechizo; skill=habilidad; talent=talento; damage=daño; healing=sanación; health=vida; life=vida; mana=maná:m;
buff=buff:m; potion=poción; food=comida; water=agua; drink=bebida; portal=portal; city=ciudad; town=pueblo;
map=mapa:m; zone=zona; area=zona; place=lugar; world=mundo; server=servidor; realm=reino; game=juego;
account=cuenta; name=nombre:m; channel=canal; message=mensaje:m; whisper=susurro; chat=chat:m; invite=invitación;
invitation=invitación; summon=invocación; cooldown=tiempo de reutilización; loot=botín; roll=tirada;
achievement=logro; reputation=reputación; profession=profesión; recipe=receta; material=material;
enchant=encantamiento; enchanter=encantador; blacksmith=herrero; jewelcrafter=joyero; alchemist=alquimista:m;
tailor=sastre:m; engineer=ingeniero; leatherworker=peletero; miner=minero; herb=hierba; ore=mineral; cloth=tela;
leather=cuero; battleground=campo de batalla; arena=arena; honor=honor; team=equipo; gear=equipo; set=conjunto;
slot=casilla; spot=lugar; time=tiempo; hour=hora; minute=minuto; second=segundo; day=día:m; night=noche:f;
week=semana; month=mes:m; year=año; moment=momento; thing=cosa; problem=problema:m; question=pregunta;
answer=respuesta; idea=idea; help=ayuda; work=trabajo; job=trabajo; house=casa; home=casa; family=familia;
man=hombre:m; woman=mujer:f; people=gente:f; person=persona; guy=tipo; kid=niño; brother=hermano; sister=hermana;
language=idioma:m; english=inglés; spanish=español; word=palabra; country=país:m; bug=error; error=error;
lag=lag:m; update=actualización; rule=regla; turn=turno; way=camino; road=camino; door=puerta; key=llave:f;
fire=fuego; ice=hielo; death=muerte:f; fight=pelea; war=guerra; horde=horda; alliance=alianza; paladin=paladín;
priest=sacerdote:m; shaman=chamán; warlock=brujo; druid=druida:m; hunter=cazador; rogue=pícaro; warrior=guerrero;
mage=mago; death knight=caballero de la muerte; stat=estadística; state=estado; strength=fuerza; stamina=aguante:m;
agility=agilidad; intellect=intelecto; spirit=espíritu; experience=experiencia; rest=descanso; break=descanso;
luck=suerte:f; chance=oportunidad; trade=comercio; sale=venta; order=orden:f; number=número; point=punto;
part=parte:f; side=lado; end=final; start=inicio; run=partida; wipe=wipe:m; pull=pull:m; add=add:m; trash=basura;
auction house=casa de subastas; auction=subasta; main tank=tanque principal; off tank=tanque secundario;
ready check=comprobación de listos; crowd control=control de masas; item level=nivel de objeto;
gear score=gear score:m; main spec=especialización principal; off spec=especialización secundaria;
alternate character=personaje secundario; random group=grupo aleatorio; world boss=jefe de mundo;
addon=complemento; add-on=complemento; addon=addon:m; test=prueba; program=programa:m; translator=traductor;
translation=traducción; version=versión; button=botón; window=ventana; screen=pantalla; command=comando;
option=opción; setting=configuración; file=archivo; folder=carpeta; page=página; site=sitio; link=enlace:m;
video=vídeo; photo=foto:f; phone=teléfono; computer=computadora; computer=ordenador; internet=internet:m;
connection=conexión; client=cliente:m; patch=parche:m; expansion=expansión; event=evento; tournament=torneo;
prize=premio; gift=regalo; school=escuela; coffee=café; beer=cerveza; morning=mañana; afternoon=tarde:f;
weekend=fin de semana:m; truth=verdad; reason=razón; case=caso; example=ejemplo; time=vez; thing=cosa;
voice=voz:f; sound=sonido; music=música; picture=imagen:f; build=build:f; spec=especialización;
rotation=rotación; macro=macro:f; bar=barra; interface=interfaz:f; mistake=error; fault=culpa;
]]

-- adjectives (masculine form; -o becomes -a for feminine)
local ADJS = [[
good=bueno; bad=malo; big=grande; small=pequeño; little=pequeño; new=nuevo; old=viejo; easy=fácil; hard=difícil;
difficult=difícil; fast=rápido; quick=rápido; slow=lento; ready=listo; full=lleno; empty=vacío; dead=muerto;
alive=vivo; busy=ocupado; tired=cansado; happy=feliz; sad=triste; angry=enojado; nice=agradable; great=genial;
awesome=genial; cool=genial; perfect=perfecto; funny=gracioso; fun=divertido; boring=aburrido;
important=importante; possible=posible; impossible=imposible; strong=fuerte; weak=débil; high=alto; low=bajo;
long=largo; short=corto; cheap=barato; expensive=caro; rare=raro; epic=épico; legendary=legendario; common=común;
normal=normal; heroic=heroico; final=final; random=aleatorio; main=principal; best=mejor; better=mejor; worse=peor; worst=peor;
first=primero; last=último; next=siguiente; same=mismo; different=diferente; correct=correcto; wrong=incorrecto;
true=verdadero; sure=seguro; safe=seguro; dangerous=peligroso; available=disponible; online=conectado;
offline=desconectado; hot=caliente; cold=frío; red=rojo; blue=azul; green=verde; black=negro; white=blanco;
yellow=amarillo; purple=morado; whole=entero; own=propio; real=real; fake=falso; crazy=loco; stupid=tonto;
smart=inteligente; lucky=afortunado; missing=faltante; open=abierto; closed=cerrado; done=hecho;
finished=terminado; lost=perdido; daily=diario; weekly=semanal; active=activo; friendly=amistoso; hostile=hostil;
magic=mágico; physical=físico; pretty=bonito; ugly=feo; interesting=interesante;
amazing=increíble; strange=extraño; weird=raro; certain=cierto; clear=claro; equal=igual; next=próximo;
calm=tranquilo; nervous=nervioso; glad=contento; worried=preocupado; broken=roto; slow=lento; installed=instalado; holy=sagrado; free=libre; welcome=bienvenido; alone=solo; sick=enfermo;
bored=aburrido; fine=bien; ok=bien; okay=bien; afk=ausente;
]]
-- these go before the noun in Spanish; these use "estar" instead of "ser"
local ADJ_PRE = "best better worse worst first last next same good bad"
local ADJ_ESTAR = "ready full empty dead alive busy tired happy sad angry sure open closed done finished lost online offline alone sick bored fine ok okay afk welcome missing available"

-- verbs (the first English word listed for a Spanish verb is the one used when reading Spanish)
local VERBS = [[
have=tener; do=hacer; make=hacer; go=ir; come=venir; want=querer; need=necesitar; know=saber; think=pensar;
believe=creer; see=ver; look=mirar; watch=mirar; look for=buscar; search=buscar; find=encontrar; give=dar;
take=tomar; get=conseguir; bring=traer; put=poner; say=decir; tell=decir; speak=hablar; talk=hablar;
ask=preguntar; answer=responder; reply=responder; understand=entender; learn=aprender; teach=enseñar; play=jugar;
win=ganar; earn=ganar; lose=perder; kill=matar; die=morir; attack=atacar; fight=pelear; defend=defender;
heal=curar; tank=tanquear; pull=pulear; buff=bufear; resurrect=resucitar; summon=invocar; invite=invitar;
join=unirse a; leave=salir; exit=salir; quit=salir; enter=entrar a; wait for=esperar; wait=esperar; hope=esperar;
stay=quedarse; stop=parar; start=empezar; begin=empezar; finish=terminar; end=terminar; follow=seguir;
continue=seguir; run=correr; walk=caminar; move=moverse; jump=saltar; skip=saltar; fly=volar; ride=montar;
use=usar; open=abrir; close=cerrar; buy=comprar; sell=vender; pay=pagar; cost=costar; change=cambiar;
trade=cambiar; send=enviar; receive=recibir; help=ayudar; work=funcionar; work=trabajar; try=intentar; love=amar; hate=odiar;
farm=farmear; loot=saquear; roll=tirar; drop=soltar; equip=equipar; carry=llevar; wear=llevar; repair=reparar;
craft=fabricar; enchant=encantar; cast=lanzar; hit=golpear; fail=fallar; miss=fallar; dodge=esquivar;
interrupt=interrumpir; dispel=disipar; taunt=provocar; kick=expulsar; ban=banear; report=reportar;
whisper=susurrar; call=llamar; read=leer; write=escribir; listen=escuchar; hear=escuchar; remember=recordar;
forget=olvidar; live=vivir; sleep=dormir; eat=comer; drink=beber; rest=descansar; return=volver; go back=volver;
come back=volver; reset=reiniciar; restart=reiniciar; check=revisar; choose=elegir; pick=elegir; add=añadir;
remove=quitar; delete=borrar; share=compartir; show=mostrar; link=linkear; explain=explicar; mean=significar;
pass=pasar; happen=pasar; spend=gastar; save=guardar; keep=guardar; level=subir de nivel; lead=liderar;
boost=boostear; wipe=wipear; let=dejar; feel=sentir; seem=parecer; meet=conocer; turn=girar; clean=limpiar; clear=limpiar;
break=romper; fix=arreglar; steal=robar; install=instalar;
download=descargar; update=actualizar; test=probar; try=probar; arrive=llegar; create=crear; study=estudiar;
travel=viajar; exist=existir; order=mandar; go up=subir; go down=bajar; lower=bajar; translate=traducir;
type=escribir; press=presionar; click=clicar; configure=configurar; enable=activar; disable=desactivar;
answer=contestar; touch=tocar; cook=cocinar; watch=ver; prefer=preferir; recommend=recomendar; matter=importar; log in=conectarse; log out=desconectarse;
]]
-- with no subject at the start of a line these mean "I ..." (need tank = necesito tanque); others are orders
local VERB_FIRST = "need want have know think believe look for search sell buy hope love hate understand remember forget see feel"
-- Spanish verbs that take "a" before a following verb
local VERB_A = "ir empezar venir aprender ayudar volver enseñar"

-- Spanish irregular verbs:  infinitive|pres=yo,tú,él,nosotros,ellos|pret=...|imperf=...|ger=|part=|imp=
local IRREGULAR = [[
ser|pres=soy,eres,es,somos,son|pret=fui,fuiste,fue,fuimos,fueron|imperf=era,eras,era,éramos,eran|part=sido|imp=sé;
estar|pres=estoy,estás,está,estamos,están|pret=estuve,estuviste,estuvo,estuvimos,estuvieron|imp=está;
tener|pres=tengo,tienes,tiene,tenemos,tienen|pret=tuve,tuviste,tuvo,tuvimos,tuvieron|imp=ten;
ir|pres=voy,vas,va,vamos,van|pret=fui,fuiste,fue,fuimos,fueron|imperf=iba,ibas,iba,íbamos,iban|ger=yendo|part=ido|imp=ve;
hacer|pres=hago,haces,hace,hacemos,hacen|pret=hice,hiciste,hizo,hicimos,hicieron|part=hecho|imp=haz;
poder|pres=puedo,puedes,puede,podemos,pueden|pret=pude,pudiste,pudo,pudimos,pudieron|ger=pudiendo;
deber|pres=debo,debes,debe,debemos,deben;
haber|pres=he,has,ha,hemos,han;
querer|pres=quiero,quieres,quiere,queremos,quieren|pret=quise,quisiste,quiso,quisimos,quisieron;
saber|pres=sé,sabes,sabe,sabemos,saben|pret=supe,supiste,supo,supimos,supieron;
venir|pres=vengo,vienes,viene,venimos,vienen|pret=vine,viniste,vino,vinimos,vinieron|ger=viniendo|imp=ven;
decir|pres=digo,dices,dice,decimos,dicen|pret=dije,dijiste,dijo,dijimos,dijeron|ger=diciendo|part=dicho|imp=di;
dar|pres=doy,das,da,damos,dan|pret=di,diste,dio,dimos,dieron;
ver|pres=veo,ves,ve,vemos,ven|pret=vi,viste,vio,vimos,vieron|part=visto;
poner|pres=pongo,pones,pone,ponemos,ponen|pret=puse,pusiste,puso,pusimos,pusieron|part=puesto|imp=pon;
traer|pres=traigo,traes,trae,traemos,traen|pret=traje,trajiste,trajo,trajimos,trajeron|ger=trayendo;
salir|pres=salgo,sales,sale,salimos,salen|imp=sal;
conocer|pres=conozco,conoces,conoce,conocemos,conocen;
parecer|pres=parezco,pareces,parece,parecemos,parecen;
pensar|pres=pienso,piensas,piensa,pensamos,piensan;
entender|pres=entiendo,entiendes,entiende,entendemos,entienden;
encontrar|pres=encuentro,encuentras,encuentra,encontramos,encuentran;
jugar|pres=juego,juegas,juega,jugamos,juegan;
perder|pres=pierdo,pierdes,pierde,perdemos,pierden;
morir|pres=muero,mueres,muere,morimos,mueren|pret=morí,moriste,murió,morimos,murieron|ger=muriendo|part=muerto;
empezar|pres=empiezo,empiezas,empieza,empezamos,empiezan;
seguir|pres=sigo,sigues,sigue,seguimos,siguen|pret=seguí,seguiste,siguió,seguimos,siguieron|ger=siguiendo;
conseguir|pres=consigo,consigues,consigue,conseguimos,consiguen|pret=conseguí,conseguiste,consiguió,conseguimos,consiguieron|ger=consiguiendo;
mover|pres=muevo,mueves,mueve,movemos,mueven;
volver|pres=vuelvo,vuelves,vuelve,volvemos,vuelven|part=vuelto;
volar|pres=vuelo,vuelas,vuela,volamos,vuelan;
cerrar|pres=cierro,cierras,cierra,cerramos,cierran;
costar|pres=cuesto,cuestas,cuesta,costamos,cuestan;
recordar|pres=recuerdo,recuerdas,recuerda,recordamos,recuerdan;
dormir|pres=duermo,duermes,duerme,dormimos,duermen|pret=dormí,dormiste,durmió,dormimos,durmieron|ger=durmiendo;
mostrar|pres=muestro,muestras,muestra,mostramos,muestran;
elegir|pres=elijo,eliges,elige,elegimos,eligen|pret=elegí,elegiste,eligió,elegimos,eligieron|ger=eligiendo;
sentir|pres=siento,sientes,siente,sentimos,sienten|pret=sentí,sentiste,sintió,sentimos,sintieron|ger=sintiendo;
defender|pres=defiendo,defiendes,defiende,defendemos,defienden;
soltar|pres=suelto,sueltas,suelta,soltamos,sueltan;
leer|pret=leí,leíste,leyó,leímos,leyeron|ger=leyendo|part=leído;
creer|pret=creí,creíste,creyó,creímos,creyeron|ger=creyendo;
traducir|pres=traduzco,traduces,traduce,traducimos,traducen|pret=traduje,tradujiste,tradujo,tradujimos,tradujeron;
probar|pres=pruebo,pruebas,prueba,probamos,prueban;
preferir|pres=prefiero,prefieres,prefiere,preferimos,prefieren|pret=preferí,preferiste,prefirió,preferimos,prefirieron|ger=prefiriendo;
recomendar|pres=recomiendo,recomiendas,recomienda,recomendamos,recomiendan;
agradecer|pres=agradezco,agradeces,agradece,agradecemos,agradecen;
abrir|part=abierto; escribir|part=escrito; romper|part=roto;
]]
-- English irregular verbs:  base=third person,past,-ing,past participle  (empty = regular)
local EN_IRREGULAR = [[
have=has,had; do=does,did,,done; go=goes,went,,gone; come=,came,,come; see=,saw,,seen; say=,said; tell=,told;
know=,knew,,known; think=,thought; find=,found; make=,made; give=,gave,,given; take=,took,,taken; get=,got;
bring=,brought; put=,put,putting; speak=,spoke,,spoken; understand=,understood; teach=,taught; win=,won,winning;
lose=,lost; fight=,fought; leave=,left; begin=,began,beginning,begun; run=,ran,running,run; fly=,flew,,flown;
ride=,rode,,ridden; buy=,bought; sell=,sold; pay=,paid; cost=,cost; send=,sent; wear=,wore,,worn; cast=,cast;
hit=,hit,hitting; read=,read; write=,wrote,,written; hear=,heard; forget=,forgot,forgetting,forgotten;
sleep=,slept; eat=,ate,,eaten; drink=,drank,,drunk; choose=,chose,,chosen; show=,showed,,shown; mean=,meant;
spend=,spent; keep=,kept; lead=,led; let=,let,letting; feel=,felt; meet=,met; break=,broke,,broken;
steal=,stole,,stolen; die=,died,dying; quit=,quit,quitting; stop=,stopped,stopping; drop=,dropped,dropping;
skip=,skipped,skipping; ban=,banned,banning; log=,logged,logging; reset=,reset,resetting; begin=,began,beginning;
]]

-- other words
local WORDS = [[
and=y; or=o; but=pero; because=porque; if=si; when=cuando; while=mientras; then=entonces; so=así que; that=que;
than=que; with=con; without=sin; for=para; to=a; from=de; of=de; in=en; on=en; at=en; by=por; about=sobre;
near=cerca de; inside=dentro; outside=fuera; behind=detrás; after=después de; before=antes de; until=hasta;
between=entre; against=contra; during=durante; here=aquí; there=allí; now=ahora; later=después; soon=pronto;
today=hoy; tomorrow=mañana; yesterday=ayer; tonight=esta noche; always=siempre; never=nunca;
sometimes=a veces; again=otra vez; also=también; too=también; only=solo; just=solo; very=muy;
really=realmente; more=más; less=menos; much=mucho; all=todo; everything=todo; nothing=nada; something=algo;
anything=algo; someone=alguien; anyone=alguien; anybody=alguien; somebody=alguien; everyone=todos;
everybody=todos; nobody=nadie; who=quién; what=qué; where=dónde; why=por qué; how=cómo; which=cuál; yes=sí;
no=no; not=no; well=bien; almost=casi; already=ya; still=todavía; yet=todavía; maybe=tal vez; up=arriba;
down=abajo; left=izquierda; right=derecha; back=atrás; together=juntos; slowly=despacio; quickly=rápido;
each=cada; every=cada; both=ambos; enough=suficiente; one=uno; two=dos; three=tres; four=cuatro; five=cinco;
six=seis; seven=siete; eight=ocho; nine=nueve; ten=diez; hundred=cien; thousand=mil; ok=ok; okay=ok;
please=por favor; thanks=gracias; sorry=perdón; hello=hola; hi=hola; hey=hola; bye=adiós; late=tarde;
early=temprano; far=lejos; fast=rápido; mine=mío; yours=tuyo; lol=jaja; haha=jaja; else=más; ago=hace;
]]
-- Spanish words that only matter when reading Spanish
local ES_WORDS = [[
e=and; u=or; del=of the; al=to the; tan=so; pues=well; como=like; ahi=there; alla=there; aca=here; eso=that;
esto=this; hacia=towards; desde=since; por=for; lo=it; conmigo=with me; contigo=with you; jaja=haha;
jajaja=haha; jeje=hehe; tambien=also; tampoco=neither; aun=still; ya=already; hay=there is; mas=more;
muchos=many; muchas=many; todos=all; todas=all; toda=all; algun=some; alguno=some; alguna=some; nadie=nobody;
ademas=also; ahorita=right now; luego=later; quizas=maybe; claro=of course; vale=ok; bueno=well; gracias=thanks;
hola=hello; adios=bye; perdon=sorry; favor=favor; falta=missing; faltan=missing; uno=one; una=a; unos=some;
unas=some; mi=my; mis=my; tu=your; tus=your; su=their; sus=their; cual=which; quien=who; donde=where;
cuanto=how much; cuantos=how many; porque=because; nada=nothing; solo=only; sobre=about; entre=between;
para=for; sin=without; con=with; de=of; en=in; que=that; si=if; cuando=when; a=to; y=and; o=or; no=no; muy=very;
]]

-- whole phrases (matched before anything else, in both directions)
local PHRASES = [[
good morning=buenos días; good afternoon=buenas tardes; good evening=buenas tardes; good night=buenas noches;
see you=nos vemos; thanks for=gracias por; thank you for=gracias por; see you later=hasta luego; see you tomorrow=hasta mañana; thank you=gracias;
thank you very much=muchas gracias; thanks a lot=muchas gracias; you are welcome=de nada;
no problem=no hay problema; excuse me=disculpa; my bad=culpa mía; how are you=cómo estás; what is up=qué tal;
i am fine=estoy bien; nice to meet you=mucho gusto; welcome back=bienvenido de nuevo; good luck=buena suerte;
have fun=diviértete; good job=buen trabajo; well played=bien jugado; good game=buena partida;
congratulations=felicidades; of course=claro; i do not know=no sé; i know=lo sé; i do not understand=no entiendo;
i do not speak spanish=no hablo español; do you speak english=hablas inglés; do you speak spanish=hablas español;
i speak a little spanish=hablo un poco de español; one moment=un momento; one second=un segundo;
wait a moment=espera un momento; be right back=ya vuelvo; i am back=ya volví; i am coming=ya voy; my name is=me llamo; what is your name=cómo te llamas;
it is a pleasure to meet you=es un placer conocerte; united states=estados unidos; on my way=voy en camino;
let us go=vamos; come on=vamos; right now=ahora mismo; at the moment=en este momento; never mind=no importa;
it does not matter=no importa; i do not care=no me importa; no way=de ninguna manera; me too=yo también;
me neither=yo tampoco; where are you=dónde estás; where are you from=de dónde eres; how much=cuánto;
how many=cuántos; how much is it=cuánto cuesta; too much=demasiado; a lot=mucho; a lot of=mucho;
a little=un poco; a bit=un poco; all right=está bien; i think so=creo que sí; i do not think so=creo que no;
just kidding=es broma; by the way=por cierto; in my opinion=en mi opinión; to be honest=para ser honesto;
let me know=avísame; for real=en serio; there is=hay; there are=hay; is there=hay; are there=hay;
there is no=no hay; there are no=no hay; out of mana=sin maná; are you ready=estás listo; i am ready=estoy listo;
not ready=no estoy listo; best in slot=mejor en casilla; for free=gratis; want to trade=quiero cambiar;
one more=uno más; one more time=una vez más; be careful=ten cuidado;
watch out=cuidado; do not move=no te muevas; do not worry=no te preocupes; hurry up=date prisa;
calm down=cálmate; thank you for the group=gracias por el grupo;
what happened=qué pasó; what do you need=qué necesitas; what are you doing=qué haces; how about you=y tú;
i agree=estoy de acuerdo; i would like=quisiera; with me=conmigo; with you=contigo; i like=me gusta >; do you like=te gusta >; i do not like=no me gusta >; we like=nos gusta >;
i am sorry=lo siento; what time=a qué hora; last spot=último lugar; let us=vamos a >; i have to go=me tengo que ir;
]]
-- English short forms written out before translating
local CONTRACT = [[
i'm=i am; im=i am; you're=you are; youre=you are; he's=he is; she's=she is; it's=it is; we're=we are;
they're=they are; i'll=i will; you'll=you will; we'll=we will; they'll=they will; he'll=he will;
she'll=she will; it'll=it will; i've=i have; you've=you have; we've=we have; they've=they have;
don't=do not; dont=do not; doesn't=does not; doesnt=does not; didn't=did not; didnt=did not; can't=can not;
cant=can not; cannot=can not; won't=will not; wont=will not; isn't=is not; isnt=is not; aren't=are not;
arent=are not; wasn't=was not; wasnt=was not; weren't=were not; couldn't=could not; shouldn't=should not;
let's=let us; lets=let us; that's=that is; thats=that is; what's=what is; whats=what is; where's=where is;
who's=who is; there's=there is; theres=there is; here's=here is; gonna=going to; wanna=want to;
gotta=have to; gimme=give me; lemme=let me; ain't=is not; y'all=you; i'd=i would;
]]
-- common English words, only used to tell English from Spanish
local EN_COMMON = "the a an is are was were be been am i you he she it we they me him her us them my your his our their this that these those have has had do does did will would can could should may might must shall of in on at to for from by with about as into like through after over between out against during without before under around among and or but if because so than too very just not no yes there here then now when where why how all any both each few more most other some such only own same up down off again once what which who whom s t get got go going went come came make made know knew think thought take took see saw want give gave use find found tell told ask work seem feel try leave call need pls one two"
-- chat shorthand, written out before translating
local SLANG_EN = [[
lfg=looking for group; lfm=looking for more; lf=looking for; lf1m=looking for 1 more; lf2m=looking for 2 more;
lf3m=looking for 3 more; lf4m=looking for 4 more; lfw=looking for work; wts=selling; wtb=buying;
wtt=want to trade; pst=whisper me; inv=invite; mats=materials; ench=enchant; jc=jewelcrafter; lw=leatherworker;
alch=alchemist; ah=auction house; heals=healer; healz=healer; dmg=damage; hc=heroic; rdy=ready; rc=ready check;
cd=cooldown; cds=cooldowns; bis=best in slot; gs=gear score; ilvl=item level; lvl=level; lvling=leveling;
xp=experience; exp=experience; prof=profession; profs=professions; rep=reputation; achiev=achievement;
achieve=achievement; bg=battleground; bgs=battlegrounds; mt=main tank; ot=off tank; cc=crowd control;
oom=out of mana; rez=resurrect; rezz=resurrect; ress=resurrect; summ=summon; pug=random group;
alt=alternate character; alts=alternate characters; dc=disconnected; inc=incoming; omw=on my way;
otw=on my way; ty=thank you; thx=thank you; tnx=thank you; thanx=thank you; tyvm=thank you very much;
nty=no thank you; np=no problem; yw=you are welcome; pls=please; plz=please; sry=sorry; mb=my bad;
gz=congratulations; grats=congratulations; gratz=congratulations; gj=good job; wp=well played; gl=good luck;
hf=have fun; glhf=good luck, have fun; gn=good night; cya=see you; wb=welcome back; brb=be right back;
bbl=be back later; bbs=be back soon; bio=bathroom break; ttyl=talk to you later; idk=I don't know;
dunno=I don't know; imo=in my opinion; tbh=to be honest; ngl=not going to lie; nvm=never mind; rn=right now;
atm=at the moment; btw=by the way; jk=just kidding; ofc=of course; obv=obviously; prob=probably;
prolly=probably; lmk=let me know; irl=in real life; iirc=if I remember correctly; afaik=as far as I know;
fyi=for your information; ikr=I know, right; hbu=how about you; wbu=how about you; wyd=what are you doing;
cuz=because; cus=because; coz=because; u=you; ur=your; ppl=people; tho=though; thru=through; msg=message;
b4=before; l8r=later; gr8=great; any1=anyone; ne1=anyone; some1=someone; every1=everyone; 2day=today;
tmrw=tomorrow; tmr=tomorrow; 2moro=tomorrow; w/e=whatever; ez=easy; k=ok; kk=ok; ye=yes; yea=yes; yeh=yes;
nah=no;
]]
local SLANG_ES = [[
q=que; k=que; ke=que; qe=que; xq=porque; xk=porque; pq=porque; pk=porque; porq=porque; x=por; xa=para; pa=para;
xfa=por favor; xfavor=por favor; porfa=por favor; porfis=por favor; porfavor=por favor; pf=por favor;
pfv=por favor; plis=por favor; pls=por favor; plz=por favor; tb=también; tmb=también; tbn=también;
tmbn=también; tbm=también; tambn=también; tmbien=también; tmp=tampoco; tpc=tampoco; bn=bien; d=de; dnd=dónde;
dond=dónde; dnada=de nada; cdo=cuando; cnd=cuando; cm=como; cmo=como; komo=como; kmo=como; dsp=después;
grax=gracias; grx=gracias; gcs=gracias; gracs=gracias; graxias=gracias; grasias=gracias; thx=gracias;
ty=gracias; ntp=no te preocupes; nse=no sé; nose=no sé; ns=no sé; nd=nada; na=nada; salu2=saludos;
slds=saludos; aki=aquí; kiero=quiero; kien=quién; kn=quién; qn=quién; ola=hola; wenas=buenas; wno=bueno;
weno=bueno; bno=bueno; vdd=verdad; msj=mensaje; mñn=mañana; mñna=mañana; finde=fin de semana; sip=sí; nop=no;
nel=no; ntc=no te creas; x2=yo también; nv=nos vemos; tons=entonces; ntonces=entonces; entons=entonces;
ps=pues; pz=pues; pos=pues; toy=estoy; tas=estás; ta=está; tamos=estamos; mu=muy; mxo=mucho; sq=es que;
aunq=aunque; xo=pero; xro=pero; algn=alguien; nesecito=necesito; nesesito=necesito; ncsito=necesito;
vamo=vamos; vms=vamos; aver=a ver; tranqui=tranquilo; dale=de acuerdo; wey=amigo; guey=amigo; güey=amigo;
pana=amigo; parce=amigo; parcero=amigo; compa=amigo; carnal=amigo; chamo=amigo; chido=genial; chevere=genial;
chévere=genial; bacan=genial; bacán=genial; guay=genial; copado=genial; pala=paladín; pally=paladín;
sacer=sacerdote; priest=sacerdote; cham=chamán; chami=chamán; chaman=chamán; lock=brujo; wl=brujo;
dk=caballero de la muerte; dudu=druida; dru=druida; caza=cazador; cazata=cazador; hunter=cazador; rogue=pícaro;
warro=guerrero; guerre=guerrero; guerro=guerrero; mage=mago; heler=sanador; hiler=sanador; healear=curar;
hilear=curar; tankear=hacer de tanque; tanquear=hacer de tanque; pt=grupo; party=grupo; banda=raid;
bandas=raids; hermandad=guild; hermandades=guilds; mazmo=mazmorra; insta=mazmorra; mazmos=mazmorras;
instas=mazmorras; lfg=busco grupo; lfm=busco gente; lf=busco; lf1m=busco 1 más; lf2m=busco 2 más;
lf3m=busco 3 más; wts=vendo; wtb=compro; wtt=cambio; inv=invitación; invi=invitación; susu=mensaje privado;
wisp=mensaje privado; whisp=mensaje privado; mp=mensaje privado; pst=mensaje privado; sumon=invocación;
sumonear=invocar; tp=teletransporte; lvl=nivel; nvl=nivel; niv=nivel; levear=subir de nivel;
leviar=subir de nivel; lvlear=subir de nivel; levelear=subir de nivel; pj=personaje; pjs=personajes;
sv=servidor; repu=reputación; profes=profesiones; herre=herrero; joye=joyero; alqui=alquimista; pele=peletero;
ingi=ingeniero; inge=ingeniero; monta=montura; resu=resurrección; bufo=buff; bufos=buffs; bufear=dar buffs;
bichos=enemigos; pulear=atraer enemigos; pullear=atraer enemigos; ninjear=robar el botín; manco=mal jugador;
mancos=malos jugadores; ventormenta=Stormwind; forjaz=Ironforge; entrañas=Undercity;
cima del trueno=Thunder Bluff; lunargenta=Silvermoon; dala=Dalaran; orgri=Orgrimmar; ogri=Orgrimmar;
pdc=Trial of the Crusader;
]]

------------------------------------------------------------------------
-- helpers
------------------------------------------------------------------------
local function Build()
local UP = { ["Á"] = "á", ["É"] = "é", ["Í"] = "í", ["Ó"] = "ó", ["Ú"] = "ú", ["Ñ"] = "ñ", ["Ü"] = "ü" }
local PLAIN = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n" }
local function lower(s) return (s:lower():gsub("\195[\128-\191]", UP)) end
local function plain(s) return (s:gsub("\195[\128-\191]", PLAIN)) end
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local function each(data, f) for k, v in data:gmatch("([^=;]+)=([^;]*)") do f(trim(k), trim(v)) end end
local function set(list) local t = {} for w in list:gmatch("%S+") do t[w] = true end return t end
local function words(s) local t = {} for w in s:gmatch("%S+") do t[#t + 1] = w end return t end
local function split2(s) local a, b = s:match("^(%S+)(.*)$") return a or s, b or "" end

-- Spanish word forms
local function esPlural1(w)
	if w == "bien" or w == "gratis" then return w end
	local p = plain(w)
	if p:match("[aeiou]$") then return w .. "s" end
	if w:match("z$") then return w:sub(1, -2) .. "ces" end
	if p:match("s$") and not w:match("és$") then return w end
	w = w:gsub("ión$", "ion"):gsub("án$", "an"):gsub("és$", "es"):gsub("ín$", "in"):gsub("ón$", "on"):gsub("ún$", "un")
	return w .. "es"
end
local function esPlural(w) local a, b = split2(w) return esPlural1(a) .. b end
local function esGender(w, mark)
	if mark then return mark end
	local p = plain((split2(w)))
	if p:match("a$") or p:match("ion$") or p:match("dad$") or p:match("tad$") or p:match("tud$") then return "f" end
	return "m"
end
local function agree(adj, g, n)
	local a, rest = split2(adj)
	if a == "bien" then return adj end
	if g == "f" and a:match("o$") then a = a:sub(1, -2) .. "a" end
	if n == "p" then a = esPlural1(a) end
	return a .. rest
end

-- Spanish verbs
local IRR = {}
for entry in IRREGULAR:gmatch("[^;]+") do
	local inf = trim(entry):match("^([^|]+)|")
	if inf then
		local e = {}
		for k, v in entry:gmatch("|(%a+)=([^|]+)") do
			v = trim(v)
			if v:find(",") then
				local t = {}
				for f in v:gmatch("[^,]+") do t[#t + 1] = f end
				e[k] = t
			else e[k] = v end
		end
		IRR[inf] = e
	end
end
local END = {
	a = { pres = { "o", "as", "a", "amos", "an" }, pret = { "é", "aste", "ó", "amos", "aron" }, imperf = { "aba", "abas", "aba", "ábamos", "aban" } },
	e = { pres = { "o", "es", "e", "emos", "en" }, pret = { "í", "iste", "ió", "imos", "ieron" }, imperf = { "ía", "ías", "ía", "íamos", "ían" } },
	i = { pres = { "o", "es", "e", "imos", "en" }, pret = { "í", "iste", "ió", "imos", "ieron" }, imperf = { "ía", "ías", "ía", "íamos", "ían" } },
}
local function conj(inf, tense, p)
	local ir = IRR[inf]
	if ir and ir[tense] then return ir[tense][p] end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	if tense == "pret" and p == 1 and e == "a" then
		if stem:match("c$") then stem = stem:sub(1, -2) .. "qu" elseif stem:match("g$") then stem = stem .. "u" elseif stem:match("z$") then stem = stem:sub(1, -2) .. "c" end
		return stem .. "é"
	end
	return stem .. END[e][tense][p]
end
local function gerund(inf)
	local ir = IRR[inf]
	if ir and ir.ger then return ir.ger end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	return stem .. (e == "a" and "ando" or "iendo")
end
local function participle(inf)
	local ir = IRR[inf]
	if ir and ir.part then return ir.part end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	return stem .. (e == "a" and "ado" or "ido")
end
local function imperative(inf)
	local ir = IRR[inf]
	if ir and ir.imp then return ir.imp end
	return conj(inf, "pres", 3)
end
local function negImp(inf)   -- "no esperes"
	local second = conj(inf, "pres", 2)
	local e = inf:match("([aei])r$")
	if not e then return second end
	if e == "a" then return (second:gsub("as$", "es")) end
	return (second:gsub("es$", "as"))
end

-- English verb forms
local EIRR = {}
each(EN_IRREGULAR, function(k, v)
	local t = {}
	for f in (v .. ","):gmatch("([^,]*),") do t[#t + 1] = f end
	EIRR[k] = t
end)
local function en3s(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[1] and ir[1] ~= "" then return ir[1] .. b end
	if a:match("[sxz]$") or a:match("[cs]h$") or a:match("o$") then a = a .. "es"
	elseif a:match("[^aeiou]y$") then a = a:sub(1, -2) .. "ies"
	else a = a .. "s" end
	return a .. b
end
local function enPast(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[2] and ir[2] ~= "" then return ir[2] .. b end
	if a:match("e$") then a = a .. "d" elseif a:match("[^aeiou]y$") then a = a:sub(1, -2) .. "ied" else a = a .. "ed" end
	return a .. b
end
local function enPP(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[4] and ir[4] ~= "" then return ir[4] .. b end
	return enPast(v)
end
local function enIng(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[3] and ir[3] ~= "" then return ir[3] .. b end
	if a:match("ie$") then a = a:sub(1, -3) .. "ying"
	elseif a:match("[^e]e$") and a ~= "be" then a = a:sub(1, -2) .. "ing"
	else a = a .. "ing" end
	return a .. b
end
local function enPlural(n)
	if n == "man" then return "men" elseif n == "woman" then return "women" elseif n == "people" then return n end
	if n:match("[sxz]$") or n:match("[cs]h$") then return n .. "es" end
	if n:match("[^aeiou]y$") then return n:sub(1, -2) .. "ies" end
	return n .. "s"
end

------------------------------------------------------------------------
-- lookup tables, built once from the lists above
------------------------------------------------------------------------
local PH = { en = {}, es = {} }          -- phrases by their first word
local function addPhrase(lang, key, entry)
	local w = words(key)
	entry.words, entry.n = w, #w
	local list = PH[lang][w[1]]
	if not list then list = {} PH[lang][w[1]] = list end
	for _, e in ipairs(list) do if e.n == entry.n and table.concat(e.words, " ") == key then return end end
	list[#list + 1] = entry
	table.sort(list, function(a, b) return a.n > b.n end)
end

local EN_NOUN, ES_NOUN = {}, {}
each(NOUNS, function(en, es)
	local mark
	es, mark = es:match("^(.-):([mf])$") or es, es:match(":([mf])$")
	local e = { es = es, g = esGender(es, mark) }
	if en:find(" ") then addPhrase("en", en, { noun = { es = es, g = e.g, n = "s", sing = es } }) else EN_NOUN[en] = EN_NOUN[en] or e end
	local s, p = plain(es), plain(esPlural(es))
	if s:find(" ") then
		addPhrase("es", s, { noun = { en = en, n = "s" } })
		addPhrase("es", p, { noun = { en = en, n = "p" } })
	else
		ES_NOUN[s] = ES_NOUN[s] or { en = en, n = "s" }
		ES_NOUN[p] = ES_NOUN[p] or { en = en, n = "p" }
	end
end)
local EN_ADJ, ES_ADJ = {}, {}
each(ADJS, function(en, es)
	EN_ADJ[en] = EN_ADJ[en] or es
	for _, g in ipairs({ "m", "f" }) do for _, n in ipairs({ "s", "p" }) do
		local f = plain(agree(es, g, n))
		ES_ADJ[f] = ES_ADJ[f] or en
	end end
end)
local PRE, ESTAR = set(ADJ_PRE), set(ADJ_ESTAR)
local APOC = { bueno = "buen", malo = "mal", primero = "primer" }
ES_ADJ.buen, ES_ADJ.mal, ES_ADJ.primer, ES_ADJ.gran = "good", "bad", "first", "great"

local EN_VERB, ES_VERB_EN, ES_REFL, ES_REST = {}, {}, {}, {}
local EN_FORM = {}
each(VERBS, function(en, es)
	local first, rest = split2(es)
	rest = trim(rest)
	local v = { inf = first }
	if first:match("se$") then v.inf = first:sub(1, -3) v.refl = true ES_REFL[v.inf] = true end
	if rest == "a" then v.a = true elseif rest ~= "" then v.rest = rest ES_REST[v.inf] = ES_REST[v.inf] or words(plain(rest)) end
	EN_VERB[en] = EN_VERB[en] or v
	ES_VERB_EN[v.inf] = ES_VERB_EN[v.inf] or en
	EN_FORM[(split2(en))] = { (split2(en)), "base" }
end)
ES_VERB_EN.ser, ES_VERB_EN.estar, ES_VERB_EN.poder, ES_VERB_EN.deber, ES_VERB_EN.haber = "be", "be", "can", "should", "have"
ES_VERB_EN.gustar = "like"
do
	local bases = {}
	for b in pairs(EN_FORM) do bases[#bases + 1] = b end
	for _, b in ipairs(bases) do
		for form, f in pairs({ ["3s"] = en3s, past = enPast, ing = enIng, pp = enPP }) do
			local w = f(b)
			if not EN_FORM[w] then EN_FORM[w] = { b, form } end
		end
	end
end
local FIRST, A_VERB = set(VERB_FIRST), set(VERB_A)

local ES_FORM = {}
do
	local function reg(form, a)
		form = plain(form)
		local l = ES_FORM[form]
		if not l then l = {} ES_FORM[form] = l end
		l[#l + 1] = a
	end
	for inf in pairs(ES_VERB_EN) do
		for _, tense in ipairs({ "pres", "pret", "imperf" }) do
			for p = 1, 5 do reg(conj(inf, tense, p), { inf = inf, mode = tense, p = p }) end
		end
		reg(inf, { inf = inf, mode = "inf" })
		reg(gerund(inf), { inf = inf, mode = "ger" })
		reg(participle(inf), { inf = inf, mode = "part" })
		reg(imperative(inf), { inf = inf, mode = "imp" })
		reg(negImp(inf), { inf = inf, mode = "imp" })
	end
end

local EN_WORD, ES_WORD = {}, {}
each(ES_WORDS, function(es, en) ES_WORD[es] = ES_WORD[es] or en end)
each(WORDS, function(en, es)
	EN_WORD[en] = EN_WORD[en] or es
	local p = plain(es)
	if p:find(" ") then addPhrase("es", p, { val = en }) else ES_WORD[p] = ES_WORD[p] or en end
end)
each(PHRASES, function(en, es)
	local kind
	if es:match(">$") then kind = "verb" es = trim(es:sub(1, -2)) end
	addPhrase("en", en, { val = es, kind = kind })
	addPhrase("es", plain(es), { val = en, kind = kind })
end)
local CONTR = {}
each(CONTRACT, function(k, v) CONTR[k] = v end)
local SLANG = { en = {}, es = {} }
each(SLANG_EN, function(k, v) if not k:find(" ") then SLANG.en[k] = v end end)
each(SLANG_ES, function(k, v) k = plain(k) if not k:find(" ") and not ES_NOUN[k] then SLANG.es[k] = v end end)

-- word sets for telling the two languages apart
local EN_ANY, ES_ANY = set(EN_COMMON), {}
for _, t in ipairs({ EN_NOUN, EN_ADJ, EN_FORM, EN_WORD, CONTR, SLANG.en }) do for k in pairs(t) do EN_ANY[k] = true end end
for _, t in ipairs({ ES_NOUN, ES_ADJ, ES_FORM, ES_WORD, SLANG.es }) do for k in pairs(t) do ES_ANY[k] = true end end
for lang, any in pairs({ en = EN_ANY, es = ES_ANY }) do
	for _, list in pairs(PH[lang]) do for _, e in ipairs(list) do for _, w in ipairs(e.words) do any[w] = true end end end
end
for _, w in ipairs({ "yo", "tu", "el", "ella", "nosotros", "ellos", "ellas", "usted", "ustedes", "la", "los", "las", "un", "le", "les", "se", "te", "nos", "es", "son" }) do ES_ANY[w] = true end

------------------------------------------------------------------------
-- splitting a line into words (short forms and slang written out, known phrases joined)
------------------------------------------------------------------------
local function prepare(text, lang)
	local keep = {}
	text = text:gsub("%b[]", function(s) keep[#keep + 1] = s return " \1" .. #keep .. "\1 " end)   -- [links] stay as they are
	text = text:gsub("¿", " "):gsub("¡", " ")
	local T = {}
	local function push(raw, depth)
		local pre, core, post = raw:match("^(%p*)(.-)(%p*)$")
		if core == "" then T[#T + 1] = { fix = raw, pre = "", post = "" } return end
		local w = lower(core)
		local key = (lang == "es") and plain(w) or w
		local exp = (depth == 0 and SLANG[lang][key]) or (lang == "en" and depth < 2 and CONTR[key])
		if exp then
			local parts = words(exp)
			local from = #T + 1
			for _, p in ipairs(parts) do push(p, depth + 1) end
			if T[from] then T[from].pre = pre .. T[from].pre T[#T].post = T[#T].post .. post end
			return
		end
		T[#T + 1] = { o = core, w = key, x = w, pre = pre, post = post }
	end
	for raw in text:gmatch("%S+") do
		local k = raw:match("^\1(%d+)\1$")
		if k then T[#T + 1] = { fix = keep[tonumber(k)], kind = "noun", pre = "", post = "" } else push(raw, 0) end
	end
	local R, i = {}, 1
	while i <= #T do
		local t, hit = T[i], nil
		local list = not t.fix and PH[lang][t.w]
		if list then
			for _, ph in ipairs(list) do
				local ok = i + ph.n - 1 <= #T
				if ok then
					for k = 2, ph.n do
						local u = T[i + k - 1]
						if u.fix or u.w ~= ph.words[k] or T[i + k - 2].post ~= "" then ok = false break end
					end
				end
				if ok then hit = ph break end
			end
		end
		if hit then
			R[#R + 1] = { fix = hit.val, noun = hit.noun, kind = hit.kind, pre = t.pre, post = T[i + hit.n - 1].post }
			i = i + hit.n
		else R[#R + 1] = t i = i + 1 end
	end
	return R
end
------------------------------------------------------------------------
-- English -> Spanish
------------------------------------------------------------------------
local SUBJ = { i = 1, you = 2, he = 3, she = 3, it = 3, we = 4, they = 5 }
local SUBJ_SHOW = { he = "él", she = "ella", they = "ellos" }
local PRON_ALONE = { i = "yo", you = "tú", he = "él", she = "ella", it = "eso", we = "nosotros", they = "ellos" }
local OBJ = { me = "me", you = "te", him = "lo", her = "la", it = "lo", us = "nos", them = "los" }
local OBJ_PREP = { me = "mí", you = "ti", him = "él", her = "ella", it = "eso", us = "nosotros", them = "ellos" }
local REFL = { "me", "te", "se", "nos", "se" }
local BE = { am = { "pres", 1 }, is = { "pres", 3 }, are = { "pres" }, was = { "imperf" }, were = { "imperf" }, be = { "inf" } }
local MODAL = { can = { "poder", "pres" }, could = { "poder", "cond" }, should = { "deber", "pres" }, must = { "deber", "pres" }, may = { "poder", "pres" }, might = { "poder", "cond" } }
local COND = { poder = { "podría", "podrías", "podría", "podríamos", "podrían" } }
local SU = { "su", "su", "sus", "sus" }
local ALGUN = { "algún", "alguna", "algunos", "algunas" }
local OTRO = { "otro", "otra", "otros", "otras" }
local ESTE, ESE = { "este", "esta", "estos", "estas" }, { "ese", "esa", "esos", "esas" }
local DET = {   -- masculine, feminine, masculine plural, feminine plural
	the = { "el", "la", "los", "las" }, a = { "un", "una", "unos", "unas" }, an = { "un", "una", "unos", "unas" },
	my = { "mi", "mi", "mis", "mis" }, your = { "tu", "tu", "tus", "tus" }, his = SU, her = SU, its = SU, their = SU,
	our = { "nuestro", "nuestra", "nuestros", "nuestras" }, this = ESTE, these = ESTE, that = ESE, those = ESE,
	some = ALGUN, any = ALGUN, other = OTRO, another = OTRO, many = { "muchos", "muchas", "muchos", "muchas" },
	no = { "ningún", "ninguna", "ningún", "ninguna" }, all = { "todo el", "toda la", "todos los", "todas las" },
}
local DET_ALONE = { the = "el", a = "un", an = "un", my = "mi", your = "tu", his = "su", her = "su", its = "su", their = "su",
	our = "nuestro", this = "esto", these = "estos", that = "eso", those = "esos", some = "algunos", any = "algún",
	other = "otro", another = "otro", many = "muchos" }
local PREP = set("with without for from of in on at by about near inside outside behind after before until between against during")
local CONJ = set("and or but because if when while then so that than")
local LOC = set("in at on near inside outside behind here there with")
local EL_FEM = set("agua arma")
local INDEF = set("anyone anybody someone somebody everyone everybody nobody who")

local function nounOf(w)
	if not w then return end
	local e = EN_NOUN[w]
	if e then return { es = e.es, g = e.g, n = "s", sing = e.es } end
	local s = w:match("^(.+)ies$")
	e = s and EN_NOUN[s .. "y"]
	if not e then s = w:match("^(.+)es$") e = s and EN_NOUN[s] end
	if not e then s = w:match("^(.+)s$") e = s and EN_NOUN[s] end
	if e then return { es = esPlural(e.es), g = e.g, n = "p", sing = e.es } end
end

local function EnEs(text)
	local T = prepare(text, "en")
	local n, out, unknown = #T, {}, 0
	local subj, sG, sN          -- who the sentence is about, and gender / number for words after "to be"
	local prev, lastN, lastG, lastWord, progressive = "start", nil, nil, nil, false
	local function W(j) local t = T[j] if t and not t.fix and not t.noun then return t.w end end
	local function glued(j) return T[j] and T[j].post == "" end
	local function emit(s) if s and s ~= "" then out[#out + 1] = s end end
	local function nounAt(j) local t = T[j] if not t then return end return t.noun or nounOf(W(j)) end
	local function verbAt(j)
		local w = W(j)
		local f = w and EN_FORM[w]
		if not f then return end
		local nx = W(j + 1)
		if nx and glued(j) and EN_VERB[f[1] .. " " .. nx] then return f[1] .. " " .. nx, f[2], j + 2 end
		if EN_VERB[f[1]] then return f[1], f[2], j + 1 end
	end
	local function isAux(w) return w and (BE[w] or MODAL[w] or w == "will" or w == "do" or w == "does" or w == "did") end
	local function takeObj(k)
		local w = W(k)
		if w and OBJ[w] and glued(k - 1) then
			local nx = W(k + 1)
			if nx and glued(k) then
				if w == "her" and (nounAt(k + 1) or EN_ADJ[nx]) then return nil, k end
				if isAux(nx) then return nil, k end
				if (w == "you" or w == "it") and verbAt(k + 1) and not nounAt(k + 1) then return nil, k end
			end
			return OBJ[w], k + 1
		end
		return nil, k
	end
	local function build(v, mode, p, neg, obj, lead)
		local cl = {}
		if v.refl then cl[#cl + 1] = REFL[p or 3] end
		if obj then cl[#cl + 1] = obj end
		local no, s = neg and "no " or "", nil
		if lead then s = no .. lead .. " " .. (mode == "ger" and gerund(v.inf) or v.inf) .. table.concat(cl)
		elseif mode == "inf" then s = no .. v.inf .. table.concat(cl)
		elseif mode == "ger" then s = gerund(v.inf) .. table.concat(cl)
		elseif mode == "imp" then
			if neg then s = "no " .. (#cl > 0 and table.concat(cl, " ") .. " " or "") .. negImp(v.inf)
			else s = imperative(v.inf) .. table.concat(cl) end
		else s = no .. (#cl > 0 and table.concat(cl, " ") .. " " or "") .. conj(v.inf, mode, p) end
		if v.rest then s = s .. " " .. v.rest end
		return s
	end

	local function verbGroup(i)
		local w = W(i)
		local j, p, neg = i, subj, false
		local aux, tense, modal, be
		if w == "do" or w == "does" or w == "did" then
			local k = i + 1
			if SUBJ[W(k) or ""] then k = k + 1 end
			if W(k) == "not" then k = k + 1 end
			if verbAt(k) then
				aux, tense, j = "do", (w == "did") and "pret" or "pres", i + 1
				if w == "does" and not p then p = 3 end
			end
		elseif w == "will" then aux, j = "will", i + 1
		elseif MODAL[w] then aux, modal, j = "modal", MODAL[w], i + 1
		elseif BE[w] then aux, be, j = "be", BE[w], i + 1 end
		if aux and SUBJ[W(j) or ""] then p = SUBJ[W(j)] subj = p j = j + 1   -- "can you", "are you"
		elseif aux and aux ~= "be" and INDEF[W(j) or ""] and glued(j) then emit(EN_WORD[W(j)]) p = 3 j = j + 1 end   -- "can someone"
		if aux and W(j) == "not" then neg = true j = j + 1 end

		if be then
			local bp = p or be[2] or ((prev == "noun") and (lastN == "p" and 5 or 3)) or ((w == "are" or w == "were") and 5) or 3
			if p then sG, sN = "m", (bp >= 4) and "p" or "s" elseif prev == "noun" then sG, sN = lastG, lastN else sG, sN = "m", (bp >= 4) and "p" or "s" end
			local tns = be[1]
			local l, f, k = verbAt(j)
			if l and f == "ing" and tns ~= "inf" then
				if l == "go" and W(k) == "to" and glued(k) and verbAt(k + 1) then      -- going to ...
					local l2, _, k2 = verbAt(k + 1)
					local obj
					obj, k2 = takeObj(k2)
					emit(build(EN_VERB[l2], "inf", bp, neg, obj, conj("ir", tns, bp) .. " a"))
					return k2, "verb"
				end
				local obj
				obj, k = takeObj(k)
				local v = EN_VERB[l]
				local s = build(v, "ger", bp, neg, obj, conj("estar", tns, bp))
				if v.a and not obj and T[k] and glued(k - 1) then s = s .. " a" end
				emit(s)
				return k, "verb"
			end
			local nx, jj = W(j), j
			if prev ~= "noun" and not p then   -- "is anyone here", "is the tank ready": look past the subject
				while nx and glued(jj) and (DET[nx] or INDEF[nx] or (nounOf(nx) and not ESTAR[nx])) do jj = jj + 1 nx = W(jj) end
				if jj > j and nx and (EN_FORM[nx] or {})[2] == "ing" and tns ~= "inf" then   -- "is your addon working"
					emit((neg and "no " or "") .. conj("estar", tns, bp))
					progressive = true
					return j, "cop"
				end
			end
			local cop = ((nx and (ESTAR[nx] or LOC[nx])) or lastWord == "where") and "estar" or "ser"
			if tns == "inf" then emit(cop) else emit((neg and "no " or "") .. conj(cop, tns, bp)) end
			return j, "cop"
		end

		local function modalForm(pp) return (modal[2] == "cond") and COND[modal[1]][pp] or conj(modal[1], "pres", pp) end
		local l, f, k = verbAt(j)
		if not l then
			if aux == "modal" then emit((neg and "no " or "") .. modalForm(p or 1)) return j, "verb" end
			if aux == "will" then return j, prev end
			return nil
		end
		local v, fw = EN_VERB[l], (split2(l))
		local mode, person, lead = nil, p, nil
		if aux == "modal" then lead, mode = modalForm(p or 1), "inf"
		elseif aux == "will" then lead, mode = conj("ir", "pres", p or 1) .. " a", "inf"
		elseif aux == "do" then
			if p then mode = tense elseif FIRST[fw] or not neg then mode, person = tense, 1 else mode = "imp" end
		else
			if f == "past" or f == "pp" then mode = "pret"
			elseif f == "ing" and progressive then mode, progressive = "ger", false
			elseif f == "ing" then
				if prev == "prep" then mode = "inf" elseif prev == "verb" or prev == "cop" then mode = "ger" else mode = "pres" end
			elseif prev == "verb" or prev == "prep" or prev == "to" then mode = "inf"
			else mode = "pres" end
			if (mode == "pres" or mode == "pret") and not person then
				if f == "3s" then person = 3
				elseif prev == "noun" then person = (lastN == "p") and 5 or 3
				elseif mode == "pret" or f == "ing" or FIRST[fw] then person = 1
				else mode = "imp" end
			end
		end
		local s, obj
		if W(k) == "to" and glued(k - 1) and glued(k) and verbAt(k + 1) and mode ~= "inf" then   -- want to go, have to go
			local l2, _, k2 = verbAt(k + 1)
			local v2 = EN_VERB[l2]
			obj, k2 = takeObj(k2)
			s = build(v, mode, person, neg, nil, lead) .. ((v.inf == "tener") and " que " or A_VERB[v.inf] and " a " or " ")
				.. build(v2, "inf", person or 3, false, obj)
			k, v = k2, v2
		else
			obj, k = takeObj(k)
			s = build(v, mode, (mode == "imp") and 2 or person, neg, obj, lead)
		end
		if v.a and not obj and T[k] and glued(k - 1) then s = s .. " a" end
		emit(s)
		return k, "verb"
	end

	local function nounPhrase(i)
		local j, det, adjs, nouns = i, nil, {}, {}
		local w = W(j)
		if w and DET[w] then det = w j = j + 1 end
		while T[j] and (j == i or glued(j - 1)) do
			local ww = W(j)
			local nn = nounAt(j)
			if #nouns == 0 and ww and EN_ADJ[ww] then adjs[#adjs + 1] = ww
			elseif nn and (#nouns == 0 or T[j].noun or not verbAt(j)) then nouns[#nouns + 1] = nn
			else break end
			j = j + 1
		end
		local parts = {}
		if #nouns == 0 then
			local g, nb = "m", "s"
			if prev == "cop" then g, nb = sG or "m", sN or "s" end
			if det then parts[1] = (#adjs > 0) and DET[det][1] or DET_ALONE[det] or det end
			for _, a in ipairs(adjs) do parts[#parts + 1] = agree(EN_ADJ[a], g, nb) end
			emit(table.concat(parts, " "))
			return j, (#adjs > 0) and "adj" or "det"
		end
		local head = nouns[#nouns]
		local idx = (head.g == "f" and 2 or 1) + (head.n == "p" and 2 or 0)
		if det then
			local d = DET[det][idx]
			if head.n == "s" and EL_FEM[plain(head.es)] and (d == "la" or d == "una") then d = (d == "la") and "el" or "un" end
			parts[1] = d
		end
		local post = {}
		for _, a in ipairs(adjs) do
			local es = EN_ADJ[a]
			if PRE[a] then
				if head.g == "m" and head.n == "s" then es = APOC[es] or es end
				parts[#parts + 1] = agree(es, head.g, head.n)
			else post[#post + 1] = agree(es, head.g, head.n) end
		end
		local h = head.es
		for k = #nouns - 1, 1, -1 do h = h .. " de " .. nouns[k].sing end
		parts[#parts + 1] = h
		for _, a in ipairs(post) do parts[#parts + 1] = a end
		emit(table.concat(parts, " "))
		lastN, lastG = head.n, head.g
		return j, "noun"
	end

	local i = 1
	while i <= n do
		local t, mark = T[i], #out
		local w = W(i)
		local nexti, kind
		if t.noun then nexti, kind = nounPhrase(i)
		elseif t.fix then emit(t.fix) nexti, kind = i + 1, t.kind or "word"
		elseif SUBJ[w] and glued(i) and (isAux(W(i + 1)) or W(i + 1) == "not" or verbAt(i + 1)) then
			subj = SUBJ[w]
			emit(SUBJ_SHOW[w])
			nexti, kind = i + 1, "subj"
		elseif w == "more" and i > 1 and glued(i) and glued(i - 1) and nounAt(i + 1) and ((W(i - 1) or ""):match("^%d") or EN_WORD[W(i - 1) or ""] and (W(i - 1) == "one" or W(i - 1) == "two" or W(i - 1) == "three" or W(i - 1) == "four" or W(i - 1) == "five")) then
			nexti, kind = nounPhrase(i + 1)   -- 2 more players = 2 jugadores más
			emit("más")
		elseif w == "to" and glued(i) and verbAt(i + 1) then
			if prev ~= "verb" then emit("para") end
			nexti, kind = i + 1, "to"
		else
			local vl = verbAt(i)
			local nn = nounOf(w) or EN_ADJ[w]
			local asVerb = isAux(w) or vl
			if vl and nn and not isAux(w) then
				if prev == "to" then asVerb = true
				elseif prev == "det" or prev == "adj" or prev == "prep" or prev == "verb" or prev == "cop" then asVerb = false
				elseif prev ~= "noun" and prev ~= "subj" and glued(i) and isAux(W(i + 1)) then asVerb = false end
			end
			if asVerb then nexti, kind = verbGroup(i) end
			if not nexti then
				if DET[w] and glued(i) and (nounAt(i + 1) or EN_ADJ[W(i + 1) or ""]) then nexti, kind = nounPhrase(i)
				elseif nn then nexti, kind = nounPhrase(i)
				elseif OBJ_PREP[w] and prev == "prep" then emit(OBJ_PREP[w])
				elseif PRON_ALONE[w] then emit(PRON_ALONE[w])
				elseif OBJ[w] then emit(OBJ_PREP[w])
				else
					local es = EN_WORD[w] or DET_ALONE[w]
					if w == "for" and (W(i + 1) or ""):match("^%d") then es = "por" end   -- for 50g
					if not es and w:find("%a") and not w:find("%d") then unknown = unknown + 1 end
					emit(es or t.o)
					kind = PREP[w] and "prep" or CONJ[w] and "conj" or "word"
					if INDEF[w] then kind, lastN, lastG = "noun", "s", "m" end   -- anyone selling = alguien vende
				end
			end
		end
		nexti = nexti or (i + 1)
		local last = T[nexti - 1]
		if #out > mark then
			out[mark + 1] = t.pre .. out[mark + 1]
			out[#out] = out[#out] .. last.post
		elseif last.post ~= "" and #out > 0 then out[#out] = out[#out] .. last.post end
		prev = kind or "word"
		lastWord = W(nexti - 1)
		if last.post:find("[%.,!%?;:]") then subj, prev, lastN = nil, "start", nil end
		i = nexti
	end
	local s = " " .. table.concat(out, " ") .. " "
	s = s:gsub(" a el ", " al "):gsub(" de el ", " del ")
	s = trim(s)
	if s:find("%?%s*$") then   -- the question opens after the last comma or full stop
		local head, tail = s:match("^(.*[%.,!;:] )(.-)$")
		s = head and (head .. "¿" .. tail) or ("¿" .. s)
	end
	return s, unknown, n
end

------------------------------------------------------------------------
-- Spanish -> English
------------------------------------------------------------------------
local ES_SUBJ = { yo = { "I", 1 }, tu = { "you", 2 }, el = { "he", 3 }, ella = { "she", 3 }, nosotros = { "we", 4 }, nosotras = { "we", 4 },
	ellos = { "they", 5 }, ellas = { "they", 5 }, usted = { "you", 3 }, ustedes = { "you", 5 } }
local CLITIC = { me = "me", te = "you", lo = "it", la = "it", le = "him", nos = "us", los = "them", las = "them", les = "them", se = "" }
local CL_P = { me = 1, te = 2, nos = 4 }
local CL_SUBJ = { me = { "I", 1 }, te = { "you", 2 }, le = { "he/she", 3 }, nos = { "we", 4 }, les = { "they", 5 } }
local ES_DET = { el = "the", la = "the", los = "the", las = "the", un = "a", una = "a", unos = "some", unas = "some", mi = "my", mis = "my",
	tu = "your", tus = "your", su = "their", sus = "their", nuestro = "our", nuestra = "our", nuestros = "our", nuestras = "our",
	este = "this", esta = "this", estos = "these", estas = "these", ese = "that", esa = "that", esos = "those", esas = "those",
	otro = "another", otra = "another", otros = "other", otras = "other", muchos = "many", muchas = "many", mucho = "much", mucha = "much",
	algun = "some", alguna = "some", algunos = "some", algunas = "some", ningun = "no", ninguna = "no", cada = "each",
	todo = "all", toda = "all", todos = "all", todas = "all", mas = "more", menos = "less" }
local EN_BE = { pres = { "am", "are", "is", "are", "are" }, past = { "was", "were", "was", "were", "were" } }
local EN_SUBJ = { "I", "you", nil, "we", "they" }
-- a bare "espera" is an order; a bare "funciona" is "(it) works": only these verbs are read as orders
local IMP = set("esperar venir ir invitar mirar dar decir seguir ayudar curar correr parar entrar salir usar matar atacar tomar poner hacer traer escuchar quedar mover resucitar invocar tirar pulear abrir cerrar revisar llamar susurrar enviar mandar dejar saltar mostrar linkear unir tanquear bufear comprar vender elegir probar descargar instalar actualizar presionar clicar activar desactivar")
local IMP_WORD = set("ven ve di haz pon sal ten da")
local ENCL = { "melo", "mela", "telo", "tela", "nos", "los", "las", "les", "me", "te", "lo", "la", "le", "se" }
local ENCL_PARTS = { melo = { "me", "lo" }, mela = { "me", "la" }, telo = { "te", "lo" }, tela = { "te", "la" } }
local ING_PREP = { sin = "without", por = "for", de = "of", al = "when" }
local MOTION = set("ir venir volver correr caminar volar llevar enviar dar decir mover hablar susurrar")
local WH = set("donde quien cual como cuando cuanto cuantos")
local ESTAR_ES = {}
ES_FORM.gusta = { { inf = "gustar", mode = "pres", p = 3 } }
ES_FORM.gustan = ES_FORM.gusta
ES_FORM.gusto = { { inf = "gustar", mode = "pret", p = 3 } }

local function verbForms(w)
	if not w then return end
	local f = ES_FORM[w]
	if f then return f end
	for _, c in ipairs(ENCL) do
		local stem = w:match("^(.+)" .. c .. "$")
		local l = stem and ES_FORM[stem]
		if l then
			local ok = {}
			for _, a in ipairs(l) do if a.mode == "inf" or a.mode == "ger" or a.mode == "imp" then ok[#ok + 1] = a end end
			if #ok > 0 then return ok, c end
		end
	end
end
local function pick(forms, ...)
	if not forms then return end
	for k = 1, select("#", ...) do
		local mode = select(k, ...)
		for _, a in ipairs(forms) do if a.mode == mode then return a end end
	end
end

local function EsEn(text)
	local T = prepare(text, "es")
	local n, out, unknown = #T, {}, 0
	local prev, neg, hold, lastInf, lastFix = "start", false, {}, nil, nil
	local function W(j) local t = T[j] if t and not t.fix and not t.noun then return t.w end end
	local function glued(j) return T[j] and T[j].post == "" end
	local function emit(s) if s and s ~= "" then out[#out + 1] = s end end
	local function isNoun(j) local t = T[j] if not t then return end return t.noun or (W(j) and ES_NOUN[W(j)]) end
	local function objects(list, inf, mode)   -- clitic pronouns -> English object words
		local o = {}
		for _, c in ipairs(list) do
			local reflexive = c == "se" or (ES_REFL[inf] and CL_P[c]) or (mode == "imp" and c == "te" and ES_REFL[inf])
			if not reflexive and CLITIC[c] and CLITIC[c] ~= "" then o[#o + 1] = CLITIC[c] end
		end
		return o
	end
	-- an infinitive at j (with pronouns stuck to it): English base form + objects, next index
	local function infAt(j, p)
		local forms, encl = verbForms(W(j))
		local a = pick(forms, "inf")
		if not a then return end
		local s = ES_VERB_EN[a.inf] or T[j].o
		local list = {}
		for _, c in ipairs(encl and (ENCL_PARTS[encl] or { encl }) or {}) do if not (p and CL_P[c] == p) then list[#list + 1] = c end end   -- irme = (I) go
		local o = objects(list, a.inf, "inf")
		return s, o, j + 1, a
	end
	local function doForm(en, tense, p, ng)
		if tense == "pres" then
			if ng then return ((p == 3) and "doesn't " or "don't ") .. en end
			return (p == 3) and en3s(en) or en
		end
		if ng then return "didn't " .. en end
		return enPast(en)
	end

	local function verb(i, forms, encl)
		local a
		local explicit = (prev == "subj" or prev == "noun")
		if encl then a = pick(forms, "imp", "inf", "ger")
		elseif neg or #hold > 0 or explicit then a = pick(forms, "pres", "pret", "imperf", "imp", "inf", "ger", "part")
		elseif prev == "verb" or prev == "prep" then a = pick(forms, "inf", "ger", "part", "pres", "pret", "imperf", "imp")
		elseif prev == "start" or prev == "conj" or prev == "word" then
			a = pick(forms, "imp")
			if not a or not IMP[a.inf] or (pick(forms, "pres") and pick(forms, "pres").p ~= 3 and not IMP_WORD[W(i)]) then a = pick(forms, "pres", "pret", "imperf", "inf", "ger", "part", "imp") end
		else a = pick(forms, "pres", "pret", "imperf", "inf", "ger", "part", "imp") end
		local inf, mode, p = a.inf, a.mode, a.p
		if prev == "noun" and p and p ~= 3 and p ~= 5 then explicit = false end   -- "que nivel eres": the noun is not the subject
		lastInf = inf
		local en = ES_VERB_EN[inf] or T[i].o
		local isBe = (inf == "ser" or inf == "estar")
		local tense = (mode == "pres") and "pres" or ((mode == "pret" or mode == "imperf") and "past") or nil
		local list = {}
		for _, c in ipairs(hold) do list[#list + 1] = c end
		if encl then for _, c in ipairs(ENCL_PARTS[encl] or { encl }) do list[#list + 1] = c end end
		local k, ng = i + 1, neg
		hold, neg = {}, false
		local tail = ES_REST[inf]   -- "subir de nivel" is one verb: skip its extra words
		if tail then
			local ok = true
			for x, tw in ipairs(tail) do if W(i + x) ~= tw or not glued(i + x - 1) then ok = false break end end
			if ok then k = i + #tail + 1 end
		end
		local parts, kind = {}, "verb"
		if tense then
			local s
			if inf == "gustar" then                       -- me gusta = I like
				local who = CL_SUBJ[list[1] or ""] or { "", 3 }
				emit(who[1])
				emit(doForm("like", tense, who[2], ng))
				local s2, o2, k2 = infAt(k)
				if s2 and glued(i) then emit("to " .. s2) for _, x in ipairs(o2) do emit(x) end k = k2 end
				return k, "verb"
			end
			-- reflexive pronoun of the same person is not an object (me voy = I go)
			local objs = {}
			for _, c in ipairs(list) do
				local same = (CL_P[c] == p) or (c == "se")
				if not same and CLITIC[c] ~= "" then objs[#objs + 1] = CLITIC[c] end
			end
			local nw = glued(i) and W(k)
			local after = nw
			if nw and inf == "estar" and pick(verbForms(nw), "ger") and glued(k) then after = W(k + 1) end   -- esta funcionando tu ...
			local nounAfter = after and (ES_DET[after] or ES_NOUN[after]) and not ESTAR_ES[after]
			if not explicit then emit(EN_SUBJ[p] or (isBe and not nounAfter and prev ~= "wh" and "it") or nil) end
			if isBe then
				s = EN_BE[tense][p] .. (ng and " not" or "")
				local g = (inf == "estar") and pick(verbForms(nw), "ger")
				if g then s = s .. " " .. enIng(ES_VERB_EN[g.inf]) k = k + 1 kind = "verb" else kind = "cop" end
			elseif inf == "ir" and nw == "a" and glued(k) and infAt(k + 1) then
				local s2, o2, k2 = infAt(k + 1, p)
				s = EN_BE[tense][p] .. (ng and " not" or "") .. " going to " .. s2
				for _, x in ipairs(o2) do objs[#objs + 1] = x end
				k = k2
			elseif inf == "tener" and nw == "que" and glued(k) and infAt(k + 1) then
				local s2, o2, k2 = infAt(k + 1, p)
				s = doForm("have", tense, p, ng) .. " to " .. s2
				for _, x in ipairs(o2) do objs[#objs + 1] = x end
				k = k2
			elseif inf == "poder" or inf == "deber" then
				if inf == "poder" then s = (tense == "pres") and (ng and "can't" or "can") or (ng and "couldn't" or "could")
				else s = ng and "shouldn't" or "should" end
				local s2, o2, k2 = infAt(k, p)
				if s2 and nw then s = s .. " " .. s2 for _, x in ipairs(o2) do objs[#objs + 1] = x end k = k2 end
			elseif inf == "haber" then
				s = ((p == 3) and "has" or "have") .. (ng and " not" or "")
				local pp = pick(verbForms(nw), "part")
				if pp then s = s .. " " .. enPP(ES_VERB_EN[pp.inf]) k = k + 1 end
			else
				if en:find(" ") and #objs == 0 and not nw then en = (split2(en)) end   -- "wait for" with nothing after it
				s = doForm(en, tense, p, ng)
				local kk = k
				if nw == "a" and glued(kk) then kk = kk + 1 end
				local s2, o2, k2 = infAt(kk, p)
				if s2 and nw and (kk == k or glued(k)) then
					s = s .. " to " .. s2
					for _, x in ipairs(o2) do objs[#objs + 1] = x end
					k = k2
				end
			end
			emit(s)
			for _, x in ipairs(objs) do emit(x) end
			return k, kind
		end
		local objs = objects(list, inf, mode)
		if en:find(" ") and #objs == 0 and not (glued(i) and W(k)) then en = (split2(en)) end
		if mode == "inf" then emit(((lastFix or ""):match("like$") and prev == "verb") and ("to " .. en) or en)
		elseif mode == "ger" then emit(enIng(en))
		elseif mode == "part" then emit(enPP(en))
		else emit((ng and "don't " or "") .. en) end
		for _, x in ipairs(objs) do emit(x) end
		return k, "verb"
	end

	local function nounPhrase(i)
		local j, det, adjs, noun = i, nil, {}, nil
		local w = W(j)
		if w and ES_DET[w] then det = ES_DET[w] j = j + 1 end
		while T[j] and (j == i or glued(j - 1)) and W(j) and ES_ADJ[W(j)] and not ES_NOUN[W(j)] and glued(j) and (isNoun(j + 1) or ES_ADJ[W(j + 1) or ""]) do
			adjs[#adjs + 1] = ES_ADJ[W(j)]
			j = j + 1
		end
		if T[j] and (j == i or glued(j - 1)) then noun = isNoun(j) end
		local parts = {}
		if det then parts[1] = det end
		if not noun then
			if T[j] and (j == i or glued(j - 1)) and W(j) and ES_ADJ[W(j)] then parts[#parts + 1] = ES_ADJ[W(j)] j = j + 1 emit(table.concat(parts, " ")) return j, "adj" end
			if j == i then j = i + 1 end
			emit(table.concat(parts, " "))
			return j, "det"
		end
		j = j + 1
		while T[j] and glued(j - 1) and W(j) and ES_ADJ[W(j)] and not (ES_NOUN[W(j)] and glued(j) and false) do
			adjs[#adjs + 1] = ES_ADJ[W(j)]
			j = j + 1
		end
		local mod
		if W(j) == "de" and glued(j - 1) and glued(j) and isNoun(j + 1) then mod = isNoun(j + 1).en j = j + 2 end
		for _, a in ipairs(adjs) do parts[#parts + 1] = a end
		if mod then parts[#parts + 1] = mod end
		parts[#parts + 1] = (noun.n == "p") and enPlural(noun.en) or noun.en
		emit(table.concat(parts, " "))
		return j, "noun"
	end

	local i = 1
	while i <= n do
		local t, mark = T[i], #out
		local w = W(i)
		local nexti, kind
		if t.noun then nexti, kind = nounPhrase(i)
		elseif t.fix then emit(t.fix) nexti, kind = i + 1, t.kind or "word" lastFix = t.fix
		else
			local forms, encl = verbForms(w)
			local nxw = glued(i) and W(i + 1)
			local nextVerb = nxw and verbForms(nxw) and not (ES_NOUN[nxw] and not ES_FORM[nxw])
			local nounNext = glued(i) and (isNoun(i + 1) or (nxw and ES_ADJ[nxw]))
			local nn = ES_NOUN[w]
			local partOnly = forms and not encl and not pick(forms, "pres", "pret", "imperf", "inf", "ger", "imp")
			if (w == "no" or w == "nunca") and nxw and (nextVerb or CLITIC[nxw]) and not ES_DET[nxw] then
				neg = true nexti, kind = i + 1, prev
			elseif CLITIC[w] and nxw and (nextVerb or (CLITIC[nxw] and not ES_DET[nxw])) and not (ES_DET[w] and ES_NOUN[nxw]) then
				hold[#hold + 1] = w nexti, kind = i + 1, prev
			elseif ES_SUBJ[w] and ((w ~= "el" and w ~= "tu") or (nextVerb and not ES_NOUN[nxw])) then
				emit(ES_SUBJ[w][1]) nexti, kind = i + 1, "subj"
			elseif (w == "para" or (w == "a" and prev ~= "verb")) and nxw and pick(ES_FORM[nxw], "inf") and not ES_NOUN[nxw] then
				local s2, o2, k2 = infAt(i + 1)
				emit("to " .. s2) for _, x in ipairs(o2) do emit(x) end
				nexti, kind = k2, "verb"
			elseif ING_PREP[w] and nxw and pick(ES_FORM[nxw], "inf") and not ES_NOUN[nxw] then
				local s2, o2, k2 = infAt(i + 1)
				emit(ING_PREP[w] .. " " .. enIng(s2)) for _, x in ipairs(o2) do emit(x) end
				nexti, kind = k2, "verb"
			elseif (w == "esta" or w == "estas") and (prev == "noun" or prev == "subj" or prev == "wh" or t.x ~= w or not (glued(i) and isNoun(i + 1))) then nexti, kind = verb(i, forms)
			elseif (w == "a" or w == "al") and prev == "verb" and (nounNext or (nxw and ES_DET[nxw])) and not MOTION[lastInf or ""] then
				if w == "al" then emit("the") end   -- "a" before a person: matar al jefe = kill the boss
				nexti, kind = i + 1, "det"
			elseif w == "porque" and prev == "start" and text:find("%?") then emit("why") kind = "wh"
			elseif w == "como" and prev == "start" and text:find("%?") then emit("how") kind = "wh"
			elseif w == "de" and prev == "cop" and lastInf == "ser" then emit("from") kind = "prep"
			elseif ES_DET[w] and nounNext then nexti, kind = nounPhrase(i)
			elseif w == "que" and (prev == "start" or t.x ~= w) then emit("what") kind = "wh"
			elseif w == "si" and (t.x ~= w or t.post ~= "" or i == n) then emit("yes") kind = "word"
			elseif ES_WORD[w] and not (forms and (prev == "subj" or neg or #hold > 0)) then
				emit(ES_WORD[w]) kind = WH[w] and "wh" or (ES_WORD[w] == "and" or ES_WORD[w] == "or" or w == "pero" or w == "porque" or w == "que" or w == "si") and "conj" or (w == "de" or w == "en" or w == "con" or w == "por" or w == "sin" or w == "para" or w == "a") and "prep" or "word"
			elseif ES_ADJ[w] and (not forms or partOnly) then nexti, kind = nounPhrase(i)
			elseif forms and not encl and not (nn and (prev == "det" or prev == "adj" or prev == "prep" or prev == "verb")) then nexti, kind = verb(i, forms)
			elseif ES_DET[w] or nn or ES_ADJ[w] then nexti, kind = nounPhrase(i)
			elseif forms then nexti, kind = verb(i, forms, encl)
			else
				if w:find("%a") and not w:find("%d") then unknown = unknown + 1 end
				emit(t.o)
			end
		end
		nexti = nexti or (i + 1)
		local last = T[nexti - 1]
		if #out > mark then
			out[mark + 1] = t.pre .. out[mark + 1]
			out[#out] = out[#out] .. last.post
		elseif last.post ~= "" and #out > 0 then out[#out] = out[#out] .. last.post end
		prev = kind or "word"
		if last.post:find("[%.,!%?;:]") then prev, neg, hold = "start", false, {} end
		i = nexti
	end
	local s = " " .. table.concat(out, " ") .. " "
	s = s:gsub(" a ([aeiou])", " an %1"):gsub(" i ", " I ")
	return trim(s), unknown, n
end

------------------------------------------------------------------------
-- public
------------------------------------------------------------------------
-- "en", "es" or nil (can't tell): counts the words that only one of the two languages has
local function Detect(text)
	text = lower(text:gsub("%b[]", " ")):gsub("¿", " "):gsub("¡", " ")
	local total, en, es = 0, 0, 0
	for raw in text:gmatch("%S+") do
		local w = plain((raw:gsub("^%p+", ""):gsub("%p+$", "")))
		if w:find("%a") and not w:find("%d") then
			total = total + 1
			local e = EN_ANY[w] or (w:match("s$") and EN_ANY[w:sub(1, -2)])
			local s = ES_ANY[w] or (w:match("s$") and ES_ANY[w:sub(1, -2)])
			if s and not e then es = es + 1 elseif e and not s then en = en + 1 end
		end
	end
	if total == 0 then return end
	if es > en and ((es >= 2 and es * 3 >= total) or (total <= 3 and en == 0)) then return "es" end
	if en > es and ((en >= 2 and en * 3 >= total) or (total <= 3 and es == 0)) then return "en" end
end
-- returns the translation, how many words were not known, and how many words there were
return EnEs, EsEn, Detect
end   -- Build

-- the tables are only built when the phrasebook is first used
local impl
local function Ready()
	if not impl then impl = { Build() } Build = nil end
	return impl
end
function PB.Detect(text) return Ready()[3](text) end
function PB.Translate(text, from, to)
	if from == "en" and to == "es" then return Ready()[1](text) end
	if from == "es" and to == "en" then return Ready()[2](text) end
end

end, ...)
