Shaggy_Module("transmogTip", function(...)
local select, UnitBuff, UnitDebuff, UnitAura, tonumber, strfind, hooksecurefunc =
	select, UnitBuff, UnitDebuff, UnitAura, tonumber, strfind, hooksecurefunc

local function addLine(self,id)
	self:AddLine("|cfff194f7New Appearance")
	self:Show()
end
-- Item Hooks -----------------------------------------------------------------
hooksecurefunc("SetItemRef", function(link, ...)
	local id = tonumber(link:match("spell:(%d+)"))
	if id then addLine(ItemRefTooltip,id) end
end)

local function attachItemTooltip(self)
	local link = select(2,self:GetItem())
	if not link then return end
	local id = select(3,strfind(link, "^|%x+|Hitem:(%-?%d+):(%d+):(%d+):(%d+):(%d+):(%d+):(%-?%d+):(%-?%d+)"))
	itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice = GetItemInfo(id)
	if itemEquipLoc == "INVTYPE_AMMO" or itemEquipLoc == "INVTYPE_NECK" or itemEquipLoc == "INVTYPE_FINGER" or itemEquipLoc == "INVTYPE_TRINKET" or itemEquipLoc == "INVTYPE_BAG" or itemEquipLoc == "INVTYPE_QUIVER" or TransmogTip_Has(tonumber(id)) then 
    return
  end
	if IsEquippableItem(id) then 
    addLine(self,id,true)
  end
end

function getItemIdFromLink(link)
end


local TransmogTip = CreateFrame("Frame")
TransmogTip:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
TransmogTip:RegisterEvent("ADDON_LOADED")
TransmogTip:SetScript("OnEvent", function(self, event, arg1, ...) onEvent(self, event, arg1, ...) end);

function onEvent(self, event, arg1, ...)
  if event == "ADDON_LOADED" then
    if TransmogTipList == nill then
      TransmogTipList = {}
    end
  end
  if event== "PLAYER_EQUIPMENT_CHANGED" then
    itemID = GetInventoryItemID("player", arg1)
    if itemID then
      if not tContains(TransmogTipList, itemID) then
        table.insert(TransmogTipList, itemID)
      end
    end
  end
end

ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(self, event, msg, ...)
  if msg:find("TRANSMOG_SYNC:") then
    itemIDStr = string.gsub(msg, "TRANSMOG_SYNC:", "")
    itemID = tonumber(itemIDStr)
    if itemID and not TransmogTip_Has(itemID) then
      table.insert(TransmogTipList, itemID)
    end
    return true
  end
end)
-- ChromieAIO: fast lookup (the list holds thousands of items), and a way to ask the server for the whole collection
local owned, ownedCount = {}, -1
function TransmogTip_Has(id)
  local list = TransmogTipList
  if not list or not id then return false end
  if #list ~= ownedCount then
    wipe(owned)
    for _, v in ipairs(list) do owned[v] = true end
    ownedCount = #list
  end
  return owned[id] == true
end

-- mod-transmog (AzerothCore) answers ".transmog sync" with one TRANSMOG_SYNC:<item> line per collected look
local syncing
function TransmogTip_Sync(done)
  if syncing then return end
  TransmogTipList = TransmogTipList or {}
  local before = #TransmogTipList
  syncing = true
  DEFAULT_CHAT_FRAME:AddMessage("|cfff194f7transmogTip|r: asking the server for your collection...")
  SendChatMessage(".transmog sync", "SAY")
  local t, last, count = 0, 0, before
  local f = CreateFrame("Frame")
  f:SetScript("OnUpdate", function(self, elapsed)
    t = t + elapsed
    if #TransmogTipList ~= count then count = #TransmogTipList last = t end
    -- done once nothing new has come in for 2 seconds (or after 30)
    if (t - last > 2 and t > 3) or t > 30 then
      self:SetScript("OnUpdate", nil)
      syncing = nil
      local n = #TransmogTipList
      DEFAULT_CHAT_FRAME:AddMessage(string.format("|cfff194f7transmogTip|r: %d appearances collected (%d new).", n, n - before))
      if done then done(n, n - before) end
    end
  end)
end

-- ShaggyAIO: the server prints "[item] has been added to your appearance collection." whenever it collects a look
-- (loot, quest rewards, equipping). Add that item to the list straight away, so tooltips are right without a full
-- ".transmog sync". The client has no transmog API to poll, so the server's messages are the only live source.
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(self, event, msg, ...)
  if type(msg) ~= "string" or not msg:find("appearance collection", 1, true) then return end
  local id = tonumber(msg:match("|Hitem:(%d+)"))
  if not id then
    local name = msg:match("%[(.-)%]")
    local link = name and select(2, GetItemInfo(name))
    id = link and tonumber(link:match("item:(%d+)"))
  end
  if id and not TransmogTip_Has(id) then
    TransmogTipList = TransmogTipList or {}
    table.insert(TransmogTipList, id)
  end
end)

GameTooltip:HookScript("OnTooltipSetItem", attachItemTooltip)
ItemRefTooltip:HookScript("OnTooltipSetItem", attachItemTooltip)
ItemRefShoppingTooltip1:HookScript("OnTooltipSetItem", attachItemTooltip)
ItemRefShoppingTooltip2:HookScript("OnTooltipSetItem", attachItemTooltip)
ItemRefShoppingTooltip3:HookScript("OnTooltipSetItem", attachItemTooltip)
ShoppingTooltip1:HookScript("OnTooltipSetItem", attachItemTooltip)
ShoppingTooltip2:HookScript("OnTooltipSetItem", attachItemTooltip)
ShoppingTooltip3:HookScript("OnTooltipSetItem", attachItemTooltip)

end, ...)
