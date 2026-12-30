extends RefCounted
const SPECS = [preload("res://physics/mica.tres"), preload("res://physics/alder.tres"), preload("res://physics/tern.tres"), preload("res://physics/kestrel.tres")]
const MODELS = [preload("res://art/mica.glb"), preload("res://art/alder.glb"), preload("res://art/tern.glb"), preload("res://art/kestrel.glb")]
const NAMES = ["Mica", "Alder", "Tern", "Kestrel"]
const CLASSES = ["Classic 4×4", "Utility pickup", "Rock crawler", "Sand buggy"]
const LENGTHS = [3.95, 4.52, 3.42, 3.46]
const PAINTS = [0, 3, 1, 2]
const SETUP = ["paint", "tyres", "rack", "tune"]
static func switch(p: Dictionary, index: int):
	var old: = str(p.vehicle)
	p.builds[old] = {}
	for k in SETUP: p.builds[old][k] = p[k]
	p.vehicle = index
	p.paint = PAINTS[index]
	p.tyres = index == 2
	p.rack = index == 0
	p.tune = false
	if p.builds.has(str(index)):
		for k in SETUP: p[k] = p.builds[str(index)][k]
