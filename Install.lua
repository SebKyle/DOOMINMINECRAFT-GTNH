local shell = require("shell")
local filesystem = require("filesystem")

local args = { ... }
local repo = args[1] or "SebKyle/DOOMINMINECRAFT-GTNH"
local branch = args[2] or "main"

local treeFile = ".doom_github_tree.json"
local treeUrl = string.format(
	"https://api.github.com/repos/%s/git/trees/%s?recursive=1",
	repo,
	branch
)

local function run(command)
	local ok, _, reason = shell.execute(command)
	return ok, reason
end

local function readAll(path)
	local file = io.open(path, "r")
	if not file then
		return nil
	end

	local content = file:read("*a")
	file:close()
	return content
end

local function eachBlobPath(treeJson)
	local paths = {}

	for object in treeJson:gmatch("%b{}") do
		if object:match('"type"%s*:%s*"blob"') then
			local path = object:match('"path"%s*:%s*"([^"]+)"')
			if path then
				table.insert(paths, path)
			end
		end
	end

	return paths
end

print(string.format("Fetching file tree for %s (%s)...", repo, branch))
local treeDownloadOk = run(string.format("wget -fq %q %q", treeUrl, treeFile))
if not treeDownloadOk then
	io.stderr:write("Failed to fetch repository tree from GitHub API.\n")
	os.exit(1)
end

local treeJson = readAll(treeFile)
if not treeJson then
	io.stderr:write("Failed to read downloaded repository tree data.\n")
	os.remove(treeFile)
	os.exit(1)
end

local files = eachBlobPath(treeJson)
os.remove(treeFile)

if #files == 0 then
	io.stderr:write("No files were found in the repository tree.\n")
	os.exit(1)
end

local downloaded = 0
local failed = 0

for _, path in ipairs(files) do
	local parent = filesystem.path(path)
	if parent and parent ~= "" and not filesystem.exists(parent) then
		filesystem.makeDirectory(parent)
	end

	local rawUrl = string.format(
		"https://raw.githubusercontent.com/%s/%s/%s",
		repo,
		branch,
		path
	)

	local ok = run(string.format("wget -fq %q %q", rawUrl, path))
	if ok then
		downloaded = downloaded + 1
		print(string.format("Downloaded: %s", path))
	else
		failed = failed + 1
		io.stderr:write(string.format("Failed: %s\n", path))
	end
end

print(string.format("Done. Downloaded %d file(s), %d failed.", downloaded, failed))

