Shaggy_Module("RecipeRadar", function(...)

function RecipeRadar_OptionsFrame_OnLoad()

   UIPanelWindows["RecipeRadarOptionsFrame"] = { area = "center" }
   RecipeRadarOptionsFrameHeaderText:SetText(RRS("Recipe Radar"))
   this:RegisterForDrag("LeftButton")

end

function RecipeRadar_OptionsFrame_Toggle()

   if (RecipeRadarOptionsFrame:IsVisible()) then
      RecipeRadarOptionsFrame:Hide()
   else
      RecipeRadarOptionsFrame:Show()
   end

end

function RecipeRadar_OptionsFrame_Init()

   RecipeRadarRealmAvailability:SetChecked(
         RecipeRadar_Options.RealmAvailability)

   RecipeRadarShowMinimapButton:SetChecked(
         RecipeRadar_Options.ShowMinimapButton)

   RecipeRadarMinimapButtonPositionSlider:SetValue(
         RecipeRadar_Options.MinimapButtonPosition)

   RecipeRadarAutoSelectRegionButton:SetChecked(
         RecipeRadar_Options.AutoSelectRegion)
   RecipeRadar_OptionsFrame_AutoSelectRegion_OnClick()
   
   RecipeRadarAutoMapVendorsButton:SetChecked(
         RecipeRadar_Options.AutoMapVendors)

end

function RecipeRadar_OptionsFrame_OnShow()

   RecipeRadar_CacheAll_MakeButton()
   RecipeRadar_OptionsFrame_Init()
   UIDropDownMenu_Initialize(RecipeRadar_ContinentDropDown,
         RecipeRadar_ContinentDropDown_Init)
   UIDropDownMenu_Initialize(RecipeRadar_RegionDropDown,
         RecipeRadar_RegionDropDown_Init)

end

function RecipeRadar_OptionsFrame_AutoSelectRegion_OnClick()

   if (RecipeRadarAutoSelectRegionButton:GetChecked()) then
   
      PlaySound("igMainMenuOptionCheckBoxOn")
      RecipeRadar_Options.AutoSelectRegion = true
      RecipeRadar_OptionsFrame_DisableDropDown(RecipeRadar_ContinentDropDown)
      RecipeRadar_OptionsFrame_DisableDropDown(RecipeRadar_RegionDropDown)

      -- auto-select the current region
      RecipeRadar_NewRegion(GetRealZoneText())
      UIDropDownMenu_ClearAll(RecipeRadar_ContinentDropDown)
      UIDropDownMenu_Initialize(RecipeRadar_ContinentDropDown,
            RecipeRadar_ContinentDropDown_Init)
      UIDropDownMenu_Initialize(RecipeRadar_RegionDropDown,
            RecipeRadar_RegionDropDown_Init)
      
   else

      PlaySound("igMainMenuOptionCheckBoxOff")
      RecipeRadar_Options.AutoSelectRegion = false
      RecipeRadar_OptionsFrame_EnableDropDown(RecipeRadar_ContinentDropDown)
      RecipeRadar_OptionsFrame_EnableDropDown(RecipeRadar_RegionDropDown)

   end

end

-----------------------------------------------------------------------------
-- Continent/region drop down code
-----------------------------------------------------------------------------

function RecipeRadar_ContinentDropDown_OnLoad()

   UIDropDownMenu_ClearAll(this)
   UIDropDownMenu_SetWidth(this, 140)

end

function RecipeRadar_ContinentDropDown_Init()

   for index, name in pairs(RecipeRadar_Continents) do

      local item = { }
      
      if ((not RecipeRadar_ContinentDropDown.selectedValue and
            index == RecipeRadar_Options.CurrentContinent) or
            index == RecipeRadar_ContinentDropDown.selectedValue) then
         item.checked = 1
      end
      
      item.text = name
      item.value = index
      item.func = RecipeRadar_ContinentDropDown_OnClick

      UIDropDownMenu_AddButton(item)

   end
   
   if (not RecipeRadar_ContinentDropDown.selectedValue) then
      UIDropDownMenu_SetSelectedValue(RecipeRadar_ContinentDropDown,
            RecipeRadar_Options.CurrentContinent)
   end

end

function RecipeRadar_ContinentDropDown_OnClick()

   UIDropDownMenu_SetSelectedValue(RecipeRadar_ContinentDropDown, this.value)
   UIDropDownMenu_Initialize(RecipeRadar_RegionDropDown,
         RecipeRadar_RegionDropDown_Init)

end

function RecipeRadar_GetContinentIndex(continent)

   for index, name in pairs(RecipeRadar_Continents) do
      if (name == continent) then
         return index
      end
   end
   return nil

end

function RecipeRadar_RegionDropDown_OnLoad()

   UIDropDownMenu_SetWidth(this, 140)

end

function RecipeRadar_RegionDropDown_Init()

   local cont = UIDropDownMenu_GetSelectedValue(RecipeRadar_ContinentDropDown)
   local regions = { }

   if (cont == 0) then

      -- create sorted list of relevant instances
      for k, v in pairs(RecipeRadar_RegionData) do
         if (v.Continent == 0) then
            table.insert(regions, k)
         end
      end
      table.sort(regions)

   else

      -- otherwise just populate with all the continent's regions
      regions = { GetMapZones(cont) }

   end

   
   for id, region in pairs(regions) do

      local item = { }
      item.text = region
      item.value = id
      item.func = RecipeRadar_RegionDropDown_OnClick

      UIDropDownMenu_AddButton(item)

   end

   if (cont == RecipeRadar_Options.CurrentContinent) then
      UIDropDownMenu_SetSelectedName(RecipeRadar_RegionDropDown,
            RecipeRadar_Options.CurrentRegion)
   else
      UIDropDownMenu_ClearAll(RecipeRadar_RegionDropDown)
   end

end

function RecipeRadar_RegionDropDown_OnClick()

   UIDropDownMenu_SetSelectedID(RecipeRadar_RegionDropDown, this:GetID())
   RecipeRadar_NewRegion(this:GetText())
   RecipeRadarListScrollFrameScrollBar:SetValue(0)
   RecipeRadar_FrameUpdate()

end

function RecipeRadar_OptionsFrame_DisableDropDown(dropdown)

   getglobal(dropdown:GetName().."Text"):SetVertexColor(
         GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
   getglobal(dropdown:GetName().."Button"):Disable()

end

function RecipeRadar_OptionsFrame_EnableDropDown(dropdown)

   getglobal(dropdown:GetName().."Text"):SetVertexColor(
         HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b)
   getglobal(dropdown:GetName().."Button"):Enable()

end

-----------------------------------------------------------------------------
-- Cache all (ChromieAIO): asks the server about every recipe Recipe Radar knows,
-- a few at a time, so none of them show as "Uncached Recipe".
-----------------------------------------------------------------------------

local cacheIDs, cacheIndex, cacheTimer, cacheRunner
local CACHE_STEP = 0.15   -- seconds between server queries (faster can get you disconnected)

local function CacheButtonText(text)
   if RecipeRadarCacheAllButton then RecipeRadarCacheAllButton:SetText(text) end
end

local function CountUncached()
   local ids, missing = { }, 0
   for _, prof in pairs(RecipeRadar_RecipeData or { }) do
      for _, recipe in ipairs(prof.Recipes or { }) do
         if recipe.ID and not ids[recipe.ID] then
            ids[recipe.ID] = true
            if not GetItemInfo(recipe.ID) then missing = missing + 1 end
         end
      end
   end
   return ids, missing
end

local function CacheFinish(stopped)
   if cacheRunner then cacheRunner:SetScript("OnUpdate", nil) end
   cacheIDs = nil
   local ids, missing = CountUncached()
   local total = 0
   for id in pairs(ids) do
      total = total + 1
      RecipeRadar_GetSafeItemInfo(id)   -- fills the name cache
   end
   CacheButtonText("Cache all recipes")
   DEFAULT_CHAT_FRAME:AddMessage(string.format("|cff33ff99Recipe Radar|r: %s - %d of %d recipes cached.%s",
         stopped and "stopped" or "done", total - missing, total,
         missing > 0 and " Some may need another pass (the server answers slowly)." or ""))
   if RecipeRadar_FrameUpdate and RecipeRadarFrame and RecipeRadarFrame:IsVisible() then RecipeRadar_FrameUpdate() end
end

function RecipeRadar_CacheAll_Toggle()
   if cacheIDs then CacheFinish(true) return end
   local ids = CountUncached()
   cacheIDs = { }
   for id in pairs(ids) do
      if not GetItemInfo(id) then table.insert(cacheIDs, id) end
   end
   if #cacheIDs == 0 then cacheIDs = nil; CacheFinish(false) return end
   cacheIndex, cacheTimer = 0, 0
   if not cacheRunner then
      cacheRunner = CreateFrame("Frame")
      RecipeRadarCacheTooltip = RecipeRadarCacheTooltip or CreateFrame("GameTooltip", "RecipeRadarCacheTooltip", UIParent, "GameTooltipTemplate")
   end
   cacheRunner:SetScript("OnUpdate", function(self, elapsed)
      cacheTimer = cacheTimer + elapsed
      if cacheTimer < CACHE_STEP then return end
      cacheTimer = 0
      cacheIndex = cacheIndex + 1
      local id = cacheIDs and cacheIDs[cacheIndex]
      if not id then CacheFinish(false) return end
      RecipeRadarCacheTooltip:SetOwner(UIParent, "ANCHOR_NONE")
      RecipeRadarCacheTooltip:SetHyperlink("item:" .. id .. ":0:0:0:0:0:0:0")
      RecipeRadarCacheTooltip:Hide()
      CacheButtonText(string.format("Caching %d / %d (click to stop)", cacheIndex, #cacheIDs))
   end)
   CacheButtonText(string.format("Caching 0 / %d (click to stop)", #cacheIDs))
end

function RecipeRadar_CacheAll_MakeButton()
   if RecipeRadarCacheAllButton then return end
   local f = RecipeRadarOptionsFrame
   f:SetHeight(390)
   local b = CreateFrame("Button", "RecipeRadarCacheAllButton", f, "UIPanelButtonTemplate")
   b:SetWidth(220) b:SetHeight(22)
   b:SetPoint("BOTTOM", f, "BOTTOM", 0, 50)
   b:SetText(cacheIDs and "Caching..." or "Cache all recipes")
   b:SetScript("OnClick", RecipeRadar_CacheAll_Toggle)
   b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine("Cache all recipes")
      GameTooltip:AddLine("Asks the server about every recipe Recipe Radar lists, so their names, icons and links show instead of \"Uncached Recipe\". Takes a few minutes; click again to stop.", 1, 1, 1, true)
      GameTooltip:Show()
   end)
   b:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

end, ...)
