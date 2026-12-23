extends RefCounted

# Player-only receipts. No authoritative data or save file is replaced on undo.
var receipt={}
var moving=Vector2i(-1,-1)

func begin(sim,index:int)->Dictionary:
	return {"day":sim.day,"index":index,"tiles":sim.regions[index].tiles,
		"stock":sim.regions[index].inventory.duplicate(),"items":[]}

func record(sim,order:Dictionary,p:Vector2i):
	var tile=sim.get_tile(order.index,p)
	order.items.append({"point":p,"tile":tile,"original":tile.duplicate(true),"paid":sim.ledger.back().amount})
	order.postings=sim.fixed_ledger.postings
	order.after=sim.regions[order.index].inventory.duplicate()
	receipt=order

func can_undo(sim)->bool:
	if receipt.is_empty() or sim.day!=receipt.day or sim.fixed_ledger.postings!=receipt.postings:return false
	var r=sim.regions[receipt.index]
	if not is_same(r.tiles,receipt.tiles) or r.inventory!=receipt.after:return false
	for item in receipt.items:
		var tile=sim.get_tile(receipt.index,item.point)
		if not is_same(tile,item.tile) or tile!=item.original or tile.remaining<=0:return false
	return true

func undo(sim)->String:
	if not can_undo(sim):return "Undo requires a new project with no intervening day, transaction or inventory change."
	var r=sim.regions[receipt.index]
	for item in receipt.items:
		r.tiles.erase(sim.key(item.point))
		sim.post("Cash","Construction assets",item.paid,"Cancel "+item.tile.id)
	for key in receipt.stock:
		if receipt.after[key]!=receipt.stock[key]:r.inventory[key]=receipt.stock[key]
	if sim.cache.size()==sim.regions.size():sim.cache[receipt.index]=null
	receipt={}
	sim.notice("Cancelled construction. Materials and payment returned.")
	sim.changed.emit()
	return "Construction cancelled. Materials and payment returned."

func move_cost(sim,tile:Dictionary)->float:
	return float(sim.catalog[tile.id].cost)*tile.level*.10

func move_error(sim,index:int,source:Vector2i,destination:Vector2i)->String:
	var tile=sim.get_tile(index,source)
	if tile.is_empty() or tile.remaining>0 or tile.get("renewal_days",0)>0:return "Choose a finished site with no work pending."
	if tile.id=="road":return "Roads must be rebuilt along their new route."
	if sim.cash<move_cost(sim,tile):return "Insufficient relocation funds."
	return sim.location_error(index,destination,tile.id)

func relocate(sim,index:int,source:Vector2i,destination:Vector2i)->String:
	var problem=move_error(sim,index,source,destination)
	if problem!="":return problem
	var r=sim.regions[index]
	var tile=sim.get_tile(index,source)
	var d=sim.catalog[tile.id]
	sim.post("Relocation expense","Cash",move_cost(sim,tile),"Move "+d.name)
	r.tiles.erase(sim.key(source))
	r.tiles[sim.key(destination)]=tile
	sim.mobility_cache.clear()
	sim.freight_cache.clear()
	if sim.cache.size()==sim.regions.size():sim.cache[index]=null
	moving=Vector2i(-1,-1)
	receipt={}
	sim.notice("Relocated "+d.name+" in "+sim.geography[index].name)
	sim.changed.emit()
	return "Relocated "+d.name
