-- ChromieAIO: shared helper for the merged packs (!Shaggy_Core, !Shaggy_Core, !Shaggy_Core).
-- Each addon inside a pack used to get the pack's private table through "...". Now that several
-- addons share one pack, each gets its own table by key so they can't overwrite each other.
if not Shaggy_NS then
	local spaces = {}
	function Shaggy_NS(key)
		local t = spaces[key]
		if not t then t = {} spaces[key] = t end
		return t
	end
end
