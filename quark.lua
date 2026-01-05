local component = require("component")
local sides = require("sides")

local config = {
	in_trans = "fa4d04e0-553e-4817-a1c9-cc184d251385",
	out_trans = "6963a922-c05a-4fa7-86cf-db1a4c0aa34a",
	fluid_in = sides.east,
	item_in = sides.down,
	fluid_trash = sides.south,
	item_trash = sides.west,
	int_side = sides.east,
	tank_side = sides.top,
	chest_side = sides.west,
}

local in_trans = component.proxy(config.in_trans)
local out_trans = component.proxy(config.out_trans)

local function transfer_fluid(amount)
	local amount_left = amount

	while true do
		if amount_left <= 0 then
			break
		end
		local to_transfer = math.min(amount_left, 16000)
		amount_left = amount_left - to_transfer

		out_trans.transferFluid(config.int_side, config.tank_side, to_transfer)
	end
end

local function transfer_item(amount)
	local amount_left = amount

	while true do
		if amount_left <= 0 then
			break
		end
		local to_transfer = math.min(amount_left, 64)
		amount_left = amount_left - to_transfer

		out_trans.transferItem(config.int_side, config.chest_side, to_transfer)
	end
end

local function process_fluid()
	-- Read fluid content
	local f = in_trans.getFluidInTank(config.fluid_in)[1]
	if f.amount == 0 then
		-- Finished processing fluids for this craft
		return false
	end
	-- Trash the fluid
	in_trans.transferFluid(config.fluid_in, config.fluid_trash)
	component.database.set(1, "ae2fc:fluid_drop", 0, string.format("{ Fluid: %s }", f.name))
	component.me_interface.setFluidInterfaceConfiguration(0, component.database.address, 1)
	transfer_fluid(f.amount * 1000)
	return true
end

local function process_item()
	local i = in_trans.getAllStacks(config.item_in)()
	if i.size == nil then
		-- There are no items
		return false
	end
	in_trans.transferItem(config.item_in, config.item_trash)
	component.database.set(2, i.name, i.damage)
	component.me_interface.setInterfaceConfiguration(component.database.address, 2, math.min(i.size * 9, 64))
	transfer_item(i.size * 9)
	return true
end

while true do
	-- Check fluids
	while true do
		if not process_fluid() then
			print("No fluid!")
			break
		end
	end

	while true do
		if not process_item() then
			print("No item!")
			break
		end
	end

	os.sleep(1)
end
