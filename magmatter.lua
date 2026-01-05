local component = require("component")
local sides = require("sides")
local event = require("event")

local config = {
  redstone_in = sides.west,
  tachyon = sides.bottom,
  enlarged = sides.south,
  interface = sides.north,
  plasma = sides.top,
  out = sides.west,
}

while true do
  local _, _, _, _, val = event.pull("redstone_changed")
  if val ~= 0 then
    goto continue
  end

  local t = component.transposer.getFluidInTank(config.tachyon)[1].amount
  if t == nil then
    goto continue
  end
  local s = component.transposer.getFluidInTank(config.enlarged)[1].amount

  local needed_plasma = (s - t) * 144 - 144
  print("Need ", needed_plasma, "plasma")

  component.transposer.transferFluid(config.tachyon, config.out, t)
  component.transposer.transferFluid(config.enlarged, config.out, s)

  local plasma_name = component.transposer.getFluidInTank(config.plasma)[1].name
  component.database.set(1, "ae2fc:fluid_drop", 0 , string.format("{ Fluid: %s }", plasma_name))
  component.me_interface.setFluidInterfaceConfiguration(0, component.database.address, 1)

  component.transposer.transferFluid(config.plasma, config.out, 144)
  component.transposer.transferFluid(config.interface, config.out, needed_plasma)

  ::continue::
end
