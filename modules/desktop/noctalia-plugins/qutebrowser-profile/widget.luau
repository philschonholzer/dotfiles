local profiles = {
	["qutebrowser-work"] = "Work",
	["qutebrowser-private"] = "Private",
}

local function showProfile(profile)
	barWidget.setText(profile or "")
	barWidget.setTooltip(profile and ("Qutebrowser profile: " .. profile) or "")
	barWidget.setVisible(profile ~= nil)
end

showProfile(nil)

if noctalia.compositor.name() == "umbriel" then
	noctalia.compositor.subscribe({ events = { "windows" } }, function(event, windows)
		if event == "reset" or event == "error" then
			showProfile(nil)
		elseif event == "windows" then
			local output = barWidget.outputName()
			for _, window in ipairs(windows or {}) do
				-- `focused` remembers focus per workspace; `active` is the current window.
				if window.active and (output == nil or window.output == output) then
					showProfile(profiles[window.app_id])
					return
				end
			end
			showProfile(nil)
		end
	end)
end
