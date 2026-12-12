extends Node2D
const Scenery := preload("res://room_paintings.gd")
static var STREET: Texture2D:
	get: return Scenery.fetch("street")
static var ROOMS: Texture2D:
	get: return Scenery.fetch("home")
const LAMP=preload("res://assets/lamp.png")
const SANS=preload("res://assets/NotoSansSC-Regular.otf")
const SERIF=preload("res://assets/NotoSerifSC-SemiBold.otf")
const GUEST_REGIONS={"chengsu":Rect2(270,8,373,1010),"douzi":Rect2(969,334,245,667)}
const SINGLE={"xiaoman":"res://assets/xiaoman.png","guests":"res://assets/guests.png"}
const PEOPLE={"acheng_yoke":"res://assets/acheng_yoke.webp","father":"res://assets/father.png","acheng":"res://assets/acheng.png","mother":"res://assets/mother.png","boatwoman":"res://assets/boatwoman.png","teaman":"res://assets/teaman.png","adu":"res://assets/adu.png"}
static var sheets:Dictionary[String,Texture2D]={}

# The walker and race echo share one atlas. Keep sheets in use by retained
# canvas items alive without loading distant characters on the title screen.
static func actor_sheet(id:String)->Texture2D:
	if not sheets.has(id):sheets[id]=load(PEOPLE[id] if PEOPLE.has(id) else SINGLE[id])
	return sheets[id]

const CREAM=Color("#f5ebd5")
const GOLD=Color("#edd092")
const MINT=Color("#c8d8c9")
const DARK=Color("#1b332ff5")
var g

static var RETURN_VIEWS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/return_views.png")
static var drawing_ink:CanvasTexture

static func make_drawing_ink()->CanvasTexture:
	var ink:=CanvasTexture.new()
	ink.diffuse_texture=load("res://assets/route_drawings.png")
	ink.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return ink
const DRAWING_REGIONS=[Rect2(105,58,446,631),Rect2(663,245,753,339),Rect2(1459,55,692,620)]

func route_drawing(kind:int,card:Rect2)->void:
	if not drawing_ink:drawing_ink=make_drawing_ink()
	var source:Rect2=DRAWING_REGIONS[kind]
	var size_:Vector2=source.size*minf(card.size.x/source.size.x,card.size.y/source.size.y)
	draw_texture_rect_region(drawing_ink,Rect2(card.get_center()-size_*.5,size_),source)

func memory_photo(kind:int,card:Rect2)->void:
	var src:Rect2
	if kind<2:
		src=Rect2(1070,449,415,427) if kind==0 else Rect2(537,66,826,350)
		draw_texture_rect_region(RETURN_VIEWS,card,photo_crop(src,card))
	else:
		src=Rect2(345,560,270,205)
		draw_texture_rect_region(STREET,card,photo_crop(src,card))

func photo_crop(src:Rect2,card:Rect2)->Rect2:
	var size_:Vector2=src.size
	var ratio:=card.size.x/card.size.y
	if size_.x>size_.y*ratio:size_.x=size_.y*ratio
	else:size_.y=size_.x/ratio
	return Rect2(src.get_center()-size_*.5,size_)

func label_text(at:Vector2,s:String,n:int=18,col:Color=CREAM,serif:=false)->void:
	draw_string(SERIF if serif else SANS,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,col)
func center(at:Vector2,s:String,n:int,col:Color=CREAM,serif:=false)->void:
	var font:Font=SERIF if serif else SANS
	label_text(at-Vector2(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x/2,0),s,n,col,serif)
func rect(x:float,y:float,w:float,h:float,c:Color)->void:
	draw_rect(Rect2(x,y,w,h),c)
func panel(r:Rect2)->void:
	draw_rect(r,DARK)
	draw_rect(r.grow(-4),Color("#bbbaa47a"),false,1)
func glow(p:Vector2,r:float)->void:
	preload("res://room_light.gd").lantern(self,p,r)
func draw_person(id:String,p:Vector2,dir:int,frame:int,scale_factor:float)->void:
	var sole := Vector2(25,6.5)*scale_factor
	if id=="douzi":sole*=0.70
	draw_texture_rect(preload("res://assets/foot_shadow.tres"),Rect2(p-sole*0.5,sole),false)
	draw_figure(id,p,dir,frame,scale_factor)

func draw_figure(id:String,p:Vector2,dir:int,frame:int,scale_factor:float)->void:
	if id=="mother_hoop":preload("res://hoop_pass.gd").paint_pose(self,p,dir,scale_factor);return
	if id=="xiaoman":
		var height:=47.0*scale_factor
		var size_:=Vector2(height*.328,height)
		var girl:=actor_sheet(id)
		var tex_scale:Vector2=girl.get_size()/Vector2(1024,1536)
		var source:=Rect2(Vector2(274,47)*tex_scale,Vector2(474,1445)*tex_scale)
		draw_texture_rect_region(girl,Rect2(p-Vector2(size_.x*.5,height),size_),source);return
	if GUEST_REGIONS.has(id):
		var height:float=(33 if id=="douzi" else 49)*scale_factor
		var r:Rect2=GUEST_REGIONS[id]
		var sz:=Vector2(height*r.size.x/r.size.y,height)
		draw_texture_rect_region(actor_sheet("guests"),Rect2(p-Vector2(sz.x*.5,sz.y),sz),r);return
	var tex:=actor_sheet(id)
	var frame_size:=tex.get_size()/4.0
	var size:=Vector2(40,54)*scale_factor
	draw_texture_rect_region(tex,Rect2(p-Vector2(20,50)*scale_factor,size),Rect2(Vector2(frame,dir)*frame_size,frame_size))
 
