--[[
	HotbarState - Shared state for hotbar between ItemController and React UI

	ItemController updates this state, React UI reads from it.
]]

local HotbarState = {}

-- Items list (set by ItemController)
HotbarState.items = {}

-- Currently equipped slot (nil = none equipped)
HotbarState.equippedSlot = nil

-- Callbacks for React to subscribe to changes
local listeners = {}

function HotbarState.setItems(items)
	HotbarState.items = items
	HotbarState._notify()
end

function HotbarState.setEquipped(slot)
	HotbarState.equippedSlot = slot
	HotbarState._notify()
end

function HotbarState.clearEquipped()
	HotbarState.equippedSlot = nil
	HotbarState._notify()
end

-- Subscribe to state changes (returns unsubscribe function)
function HotbarState.subscribe(callback)
	table.insert(listeners, callback)
	return function()
		local index = table.find(listeners, callback)
		if index then
			table.remove(listeners, index)
		end
	end
end

function HotbarState._notify()
	for _, callback in ipairs(listeners) do
		task.spawn(callback)
	end
end

return HotbarState
