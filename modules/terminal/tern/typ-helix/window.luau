-- Open .typ files in the patched Helix editor instead of Tern's file editor.
local helix_bin = "@HELIX@"

local started = false
local pending = {}

local function shell_quote(value)
	local escaped = string.gsub(value, "'", "'\\''")
	return "'" .. escaped .. "'"
end

local function helix_command(req)
	local target = req.path
	if req.line ~= nil then
		target = target .. ":" .. tostring(req.line)
		if req.col ~= nil then
			target = target .. ":" .. tostring(req.col)
		end
	end
	return helix_bin .. " " .. shell_quote(target)
end

local function launch(cx, req)
	local directory = string.match(req.path, "^(.*)/[^/]+$") or "/"
	if directory == "" then
		directory = "/"
	end
	return cx.hosts:terminal(req.host or "local", {
		cwd = directory,
		command = helix_command(req),
	})
end

local function is_typst(path)
	return string.sub(path, -4):lower() == ".typ"
end

tern.route.open(function(req, cx)
	if not is_typst(req.path) then
		return nil
	end
	if not started then
		table.insert(pending, {
			path = req.path,
			host = req.host,
			line = req.line,
			col = req.col,
		})
		return { handled = true }
	end
	local ok, pane = pcall(launch, cx, req)
	if not ok or pane == nil then
		local detail = ok and "Helix did not open a terminal" or tostring(pane)
		cx:toast("error", "Could not open Typst file in Helix", detail)
		return nil
	end
	return { handled = true }
end)

tern.on("window_start", function(cx)
	started = true
	local queued = pending
	pending = {}
	for _, req in ipairs(queued) do
		local ok, pane = pcall(launch, cx, req)
		if not ok or pane == nil then
			local detail = ok and "Helix did not open a terminal" or tostring(pane)
			cx:toast("error", "Could not open Typst file in Helix", detail)
		end
	end
end)
