class_name C

const LEVEL_TILEMAP_DIR = "res://level_maps"
const LEVEL_DATA_FILE = "res://level_map_data/base_levels.json"
const LEVEL_DATA_BIN_FILE = "res://level_map_data/base_levels.bin"
const LEVEL_TILEMAP_TEMPLATE_FILE = "res://level_map.tscn"

enum Cell {Empty, Mush, Brick, Steel, Exit, ExitOpen, Key, Lock, Dollar, Guard,
	Cement, Hole, Air, Water, MushWater, Jelly, Bomb, Gun, Tnt,
	PortalBlue, PortalGreen, PortalPurple, PortalRed, PortalYellow}
const portal_cells = [Cell.PortalBlue, Cell.PortalGreen, Cell.PortalPurple, Cell.PortalRed, Cell.PortalYellow]
const pickup_cells = [Cell.Key, Cell.Dollar, Cell.Cement, Cell.Air]

const portal_dir_offset = 100
static func int_to_cell(p_int):
	return [p_int % portal_dir_offset, p_int / portal_dir_offset]
static func portal_cell_to_int(p_enum, p_alt):
	return p_alt * portal_dir_offset + p_enum

const ATLAS_TO_ENUM = {
	Vector2i(-1,-1): Cell.Empty,
	Vector2i(0,0) : Cell.Mush,
	Vector2i(1,0) : Cell.Brick,
	Vector2i(2,0) : Cell.Steel,
	Vector2i(3,0) : Cell.Exit,
	Vector2i(4,0) : Cell.ExitOpen,
	Vector2i(0,1) : Cell.Key,
	Vector2i(1,1) : Cell.Lock,
	Vector2i(2,1) : Cell.Dollar,
	Vector2i(3,1) : Cell.Guard,
	Vector2i(0,2) : Cell.Cement,
	Vector2i(1,2) : Cell.Hole,
	Vector2i(2,2) : Cell.Air,
	Vector2i(3,2) : Cell.Water,
	Vector2i(4,2) : Cell.MushWater,
	Vector2i(0,3) : Cell.Jelly,
	Vector2i(1,3) : Cell.Bomb,
	Vector2i(2,3) : Cell.Gun,
	Vector2i(3,3) : Cell.Tnt,
	Vector2i(0,4) : Cell.PortalBlue,
	Vector2i(1,4) : Cell.PortalGreen,
	Vector2i(2,4) : Cell.PortalPurple,
	Vector2i(3,4) : Cell.PortalRed,
	Vector2i(4,4) : Cell.PortalYellow,
}
