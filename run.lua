plugin = {}

local PLUGIN_ID = "bal"
local PLUGIN_NAME = "Ballerina bal"
local PLUGIN_VERSION = "0.1.0"
local REQUIRED_BINARY = "bal"

local function trim(value)
    return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function lower(value)
    return trim(value):lower()
end

local function split_lines(value)
    local text = tostring(value or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    local lines = {}
    if text == "" then
        return lines
    end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        lines[#lines + 1] = line
    end
    return lines
end

local function shell_quote(value)
    return "'" .. tostring(value or ""):gsub("'", "'\\''") .. "'"
end

local function join_path(...)
    local parts = {}
    for index = 1, select("#", ...) do
        local part = trim(select(index, ...))
        if part ~= "" then
            if #parts == 0 then
                parts[#parts + 1] = part:gsub("[/\\]+$", "")
            else
                parts[#parts + 1] = part:gsub("^[/\\]+", ""):gsub("[/\\]+$", "")
            end
        end
    end
    if #parts == 0 then
        return "."
    end
    return table.concat(parts, "/")
end

local function shallow_copy(value)
    local copy = {}
    for key, item in pairs(value or {}) do
        copy[key] = item
    end
    return copy
end

local function merge_tables(left, right)
    local merged = shallow_copy(type(left) == "table" and left or {})
    for key, value in pairs(type(right) == "table" and right or {}) do
        merged[key] = value
    end
    if next(merged) == nil then
        return nil
    end
    return merged
end

local function read_field(value, key)
    if value == nil then
        return nil
    end
    local ok, result = pcall(function()
        return value[key]
    end)
    if ok then
        return result
    end
    return nil
end

local function sequence_values(value)
    if type(value) ~= "table" and type(value) ~= "userdata" then
        return {}
    end
    local items = {}
    local ok = pcall(function()
        for _, item in ipairs(value) do
            items[#items + 1] = item
        end
    end)
    if not ok then
        return {}
    end
    return items
end

local function object_flags(value)
    local raw = read_field(value, "flags")
    if type(raw) ~= "table" and type(raw) ~= "userdata" then
        return {}
    end
    local flags = {}
    local ok = pcall(function()
        for _, item in ipairs(raw) do
            local cleaned = trim(item)
            if cleaned ~= "" then
                flags[#flags + 1] = cleaned
            end
        end
    end)
    if not ok then
        return {}
    end
    return flags
end

local function collect_flags(context, packages)
    local result = {}
    local seen = {}
    local function add_from(object)
        for _, flag in ipairs(object_flags(object)) do
            if not seen[flag] then
                seen[flag] = true
                result[#result + 1] = flag
            end
        end
    end
    add_from(context)
    add_from(read_field(context, "request"))
    for _, pkg in ipairs(packages or {}) do
        add_from(pkg)
    end
    return result
end

local function flag_value(flags, key)
    local prefix = lower(trim(key)) .. "="
    for _, flag in ipairs(flags or {}) do
        local cleaned = trim(flag)
        if lower(cleaned):sub(1, #prefix) == prefix then
            return trim(cleaned:sub(#prefix + 1))
        end
    end
    return nil
end

local function emit_event(context, name, payload)
    if context == nil or context.events == nil then
        return
    end
    local fn = context.events[name]
    if type(fn) == "function" then
        fn(payload)
    end
end

local function begin_step(context, label)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.begin_step
    if type(fn) == "function" then
        fn(label)
    end
end

local function tx_success(context)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.success
    if type(fn) == "function" then
        fn()
    end
end

local function tx_failed(context, message)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.failed
    if type(fn) == "function" then
        fn(message)
    end
end

local function log_warn(context, message)
    if context == nil or context.log == nil then
        return
    end
    local fn = context.log.warn
    if type(fn) == "function" then
        fn(message)
    end
end

local function normalize_run_result(first, second, third, fourth, fifth)
    if type(first) == "table" then
        if first.stdout == nil then
            first.stdout = first.stdoutText or ""
        end
        if first.stderr == nil then
            first.stderr = first.stderrText or ""
        end
        if first.exitCode == nil then
            first.exitCode = first.exit_code or first.code or first.status
        end
        if first.success == nil and first.ok ~= nil then
            first.success = first.ok
        end
        if first.success == nil and first.exitCode ~= nil then
            first.success = first.exitCode == 0
        end
        return first
    end

    local result = {}

    local function merge_exec_like(value)
        for _, key in ipairs({ "success", "ok", "stdout", "stderr", "exitCode", "exit_code", "code", "status", "stdoutText", "stderrText" }) do
            local ok, item = pcall(function()
                return value[key]
            end)
            if ok and item ~= nil and result[key] == nil then
                result[key] = item
            end
        end
    end

    local function apply_scalar(value)
        local value_type = type(value)
        if value_type == "table" then
            for key, item in pairs(value or {}) do
                result[key] = item
            end
        elseif value_type == "userdata" then
            merge_exec_like(value)
        elseif value_type == "boolean" then
            if result.success == nil then
                result.success = value
            end
        elseif value_type == "number" then
            if result.exitCode == nil then
                result.exitCode = value
            end
        elseif value_type == "string" then
            if result.stdout == nil then
                result.stdout = value
            elseif result.stderr == nil then
                result.stderr = value
            end
        end
    end

    apply_scalar(first)
    apply_scalar(second)
    apply_scalar(third)
    apply_scalar(fourth)
    apply_scalar(fifth)

    if result.stdout == nil then
        result.stdout = result.stdoutText or ""
    end
    if result.stderr == nil then
        result.stderr = result.stderrText or ""
    end
    if result.exitCode == nil then
        result.exitCode = result.exit_code or result.code or result.status
    end
    if result.success == nil and result.ok ~= nil then
        result.success = result.ok
    end
    if result.success == nil and result.exitCode ~= nil then
        result.success = result.exitCode == 0
    end

    return result
end

local function run_exec(context, command)
    local first, second, third, fourth, fifth
    if context ~= nil and context.exec ~= nil and type(context.exec.run) == "function" then
        first, second, third, fourth, fifth = context.exec.run(command)
    elseif reqpack ~= nil and reqpack.exec ~= nil and type(reqpack.exec.run) == "function" then
        first, second, third, fourth, fifth = reqpack.exec.run(command)
    else
        first = {
            success = false,
            stdout = "",
            stderr = "missing ReqPack exec runner",
            exitCode = 127,
        }
    end
    return normalize_run_result(first, second, third, fourth, fifth)
end

local function command_exists(context, binary)
    local result = run_exec(context, "command -v " .. shell_quote(binary) .. " >/dev/null 2>&1")
    return result ~= nil and result.success == true
end

local function home_dir()
    if os ~= nil and type(os.getenv) == "function" then
        local value = trim(os.getenv("HOME") or os.getenv("USERPROFILE") or "")
        if value ~= "" then
            return value
        end
    end
    return "/home/test"
end

local function repositories_root()
    return join_path(home_dir(), ".ballerina", "repositories")
end

local function path_exists(path)
    local cleaned = trim(path)
    if cleaned == "" then
        return false
    end
    local file = io.open(cleaned, "rb")
    if file ~= nil then
        file:close()
        return true
    end
    local result = run_exec(nil, "test -e " .. shell_quote(cleaned))
    return result ~= nil and result.success == true
end

local function read_file(path)
    local handle = io.open(path, "rb")
    if handle ~= nil then
        local content = handle:read("*a")
        handle:close()
        return content
    end
    local result = run_exec(nil, "cat " .. shell_quote(path))
    if result ~= nil and result.success == true then
        return result.stdout
    end
    return nil
end

local function list_dir(path)
    local result = run_exec(nil, "ls -1A " .. shell_quote(path))
    if result == nil or result.success ~= true then
        return nil
    end
    local entries = {}
    for _, line in ipairs(split_lines(result.stdout)) do
        local cleaned = trim(line)
        if cleaned ~= "" then
            entries[#entries + 1] = cleaned
        end
    end
    table.sort(entries)
    return entries
end

local function parse_json_string_field(content, key)
    local pattern = '"' .. key .. '"%s*:%s*"([^"]*)"'
    local value = tostring(content or ""):match(pattern)
    if value == nil then
        return nil
    end
    value = value:gsub('\\"', '"')
    value = value:gsub('\\n', '\n')
    value = value:gsub('\\r', '\r')
    value = value:gsub('\\/', '/')
    value = value:gsub('\\\\', '\\')
    return trim(value)
end

local function parse_json_array_field(content, key)
    local body = tostring(content or ""):match('"' .. key .. '"%s*:%s*%[(.-)%]')
    local values = {}
    if body == nil then
        return values
    end
    for item in body:gmatch('"([^"]*)"') do
        values[#values + 1] = trim(item)
    end
    return values
end

local function parse_selector(value)
    local cleaned = trim(value)
    if cleaned == "" then
        return nil, nil
    end
    local name, version = cleaned:match("^([^:]+):(.+)$")
    if name ~= nil then
        return trim(name), trim(version)
    end
    return cleaned, nil
end

local function parse_org_name(selector)
    local cleaned = trim(selector)
    local org, name = cleaned:match("^([^/]+)/([^/]+)$")
    if org == nil then
        return nil, nil
    end
    return trim(org), trim(name)
end

local function package_selector(pkg)
    if pkg == nil then
        return ""
    end
    local name = trim(pkg.name)
    local version = trim(pkg.version)
    if name == "" then
        return ""
    end
    if version ~= "" and name:find(":", 1, true) == nil then
        return name .. ":" .. version
    end
    return name
end

local function item_package_id(name, version)
    if trim(version) == "" then
        return name
    end
    return name .. ":" .. version
end

local function build_pull_command(selector, repository)
    local parts = { "bal", "pull", selector }
    if trim(repository) ~= "" then
        parts[#parts + 1] = "--repository=" .. trim(repository)
    end
    for index, part in ipairs(parts) do
        parts[index] = shell_quote(part)
    end
    return table.concat(parts, " ")
end

local function build_push_local_command(path, repository)
    local parts = { "bal", "push" }
    if trim(repository) ~= "" then
        parts[#parts + 1] = "--repository"
        parts[#parts + 1] = trim(repository)
    end
    parts[#parts + 1] = path
    for index, part in ipairs(parts) do
        parts[index] = shell_quote(part)
    end
    return table.concat(parts, " ")
end

local function build_search_command(prompt)
    return table.concat({ shell_quote("bal"), shell_quote("search"), shell_quote(prompt) }, " ")
end

local function parse_search_output(stdout)
    local items = {}
    local lines = split_lines(stdout)
    for _, line in ipairs(lines) do
        local org, name, version = line:match("([%w_%.%-]+)/([%w_%.%-]+):([%w%._%-]+)")
        if org ~= nil then
            items[#items + 1] = {
                name = org .. "/" .. name,
                packageId = org .. "/" .. name .. ":" .. version,
                version = version,
                summary = trim(line),
                description = trim(line),
                installed = false,
                status = "available",
                packageType = "library",
            }
        end
    end
    return items
end

local function read_cached_package(repository_id, org, name, version, platform)
    local base_dir = join_path(repositories_root(), repository_id, "bala", org, name, version, platform)
    local package_json = read_file(join_path(base_dir, "package.json"))
    if package_json == nil then
        return nil
    end
    local item = {
        name = org .. "/" .. name,
        packageId = item_package_id(org .. "/" .. name, version),
        version = version,
        installed = true,
        status = "installed",
        packageType = "library",
        repository = repository_id,
        extraFields = {
            platform = platform,
            cachePath = base_dir,
        },
    }
    local licenses = parse_json_array_field(package_json, "licenses")
    local authors = parse_json_array_field(package_json, "authors")
    local keywords = parse_json_array_field(package_json, "keywords")
    local source_repository = parse_json_string_field(package_json, "sourceRepository") or parse_json_string_field(package_json, "repository")
    local visibility = parse_json_string_field(package_json, "visibility")
    local ballerina_version = parse_json_string_field(package_json, "ballerinaVersion")
    local template = parse_json_string_field(package_json, "template")
    local icon = parse_json_string_field(package_json, "icon")

    item.summary = parse_json_string_field(package_json, "summary") or parse_json_string_field(package_json, "description")
    item.description = parse_json_string_field(package_json, "description") or item.summary
    item.license = licenses[1]
    item.homepage = parse_json_string_field(package_json, "homepage")
    item.repositoryUrl = source_repository

    local extras = shallow_copy(item.extraFields)
    if #licenses > 0 then
        extras.licenses = table.concat(licenses, ",")
    end
    if #authors > 0 then
        extras.authors = table.concat(authors, ",")
    end
    if #keywords > 0 then
        extras.keywords = table.concat(keywords, ",")
    end
    if visibility ~= nil and visibility ~= "" then
        extras.visibility = visibility
    end
    if ballerina_version ~= nil and ballerina_version ~= "" then
        extras.ballerinaVersion = ballerina_version
    end
    if template ~= nil and template ~= "" then
        extras.template = template
    end
    if icon ~= nil and icon ~= "" then
        extras.icon = icon
    end
    item.extraFields = extras
    return item
end

local function scan_cached_packages()
    local items = {}
    local seen = {}
    local repositories = list_dir(repositories_root()) or {}
    for _, repository_id in ipairs(repositories) do
        local bala_root = join_path(repositories_root(), repository_id, "bala")
        if path_exists(bala_root) then
            for _, org in ipairs(list_dir(bala_root) or {}) do
                local org_root = join_path(bala_root, org)
                for _, name in ipairs(list_dir(org_root) or {}) do
                    local name_root = join_path(org_root, name)
                    for _, version in ipairs(list_dir(name_root) or {}) do
                        local version_root = join_path(name_root, version)
                        for _, platform in ipairs(list_dir(version_root) or {}) do
                            local item = read_cached_package(repository_id, org, name, version, platform)
                            if item ~= nil then
                                local key = repository_id .. "::" .. item.packageId .. "::" .. platform
                                if not seen[key] then
                                    seen[key] = true
                                    items[#items + 1] = item
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    table.sort(items, function(left, right)
        if lower(left.name) == lower(right.name) then
            if lower(left.version) == lower(right.version) then
                return lower(left.repository) < lower(right.repository)
            end
            return lower(left.version) < lower(right.version)
        end
        return lower(left.name) < lower(right.name)
    end)
    return items
end

local function compare_versions(left, right)
    local function split_version(value)
        local parts = {}
        for token in tostring(value or ""):gmatch("[^%.%-_]+") do
            local num = tonumber(token)
            parts[#parts + 1] = num or token
        end
        return parts
    end
    local a = split_version(left)
    local b = split_version(right)
    local max_len = math.max(#a, #b)
    for index = 1, max_len do
        local av = a[index]
        local bv = b[index]
        if av == nil and bv ~= nil then
            return -1
        end
        if av ~= nil and bv == nil then
            return 1
        end
        if type(av) == "number" and type(bv) == "number" then
            if av < bv then
                return -1
            elseif av > bv then
                return 1
            end
        else
            local as = tostring(av or "")
            local bs = tostring(bv or "")
            if as < bs then
                return -1
            elseif as > bs then
                return 1
            end
        end
    end
    return 0
end

local function remove_path(context, path)
    local result = run_exec(context, "rm -rf " .. shell_quote(path))
    return result ~= nil and (result.success == true or result.exitCode == 0 or not path_exists(path))
end

function plugin.getName()
    return PLUGIN_NAME
end

function plugin.getVersion()
    return PLUGIN_VERSION
end

function plugin.getRequirements()
    return {}
end

function plugin.getCategories()
    return { "programming-language", "package-manager", "ballerina" }
end

function plugin.getMissingPackages(context)
    if command_exists(context, REQUIRED_BINARY) then
        return {}
    end
    return { REQUIRED_BINARY }
end

function plugin.getSecurityMetadata()
    return {
        role = "package-manager",
        capabilities = {},
        ecosystemScopes = { "ballerina" },
        writeScopes = { "user-home-subpath:.ballerina/repositories" },
        networkScopes = { "central.ballerina.io" },
        privilegeLevel = "none",
        purlType = "ballerina",
    }
end

function plugin.init()
    return true
end

function plugin.install(context, packages)
    if not command_exists(context, REQUIRED_BINARY) then
        local message = "bal binary not available"
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end

    local request = read_field(context, "request") or {}
    packages = sequence_values(packages)
    if #packages == 0 then
        packages = sequence_values(read_field(request, "packages"))
    end
    local local_path = trim(read_field(request, "localPath") or read_field(context, "localPath") or "")
    if local_path ~= "" then
        return plugin.installLocal(context, local_path)
    end

    local flags = collect_flags(context, packages)
    local repository = flag_value(flags, "repository")
    local results = {}

    for _, pkg in ipairs(packages or {}) do
        local selector = package_selector(pkg)
        if selector ~= "" then
            begin_step(context, "Pull Ballerina package " .. selector)
            local command = build_pull_command(selector, repository)
            local result = run_exec(context, command)
            if result == nil or result.success ~= true then
                local message = trim((result and result.stderr) or (result and result.stdout) or "bal pull failed")
                tx_failed(context, message)
                emit_event(context, "failed", message)
                return false, message
            end
            local name, version = parse_selector(selector)
            results[#results + 1] = {
                name = name,
                packageId = item_package_id(name, version),
                version = version,
                installed = true,
                status = "installed",
                packageType = "library",
                repository = repository ~= nil and repository or "central.ballerina.io",
            }
            emit_event(context, "installed", results[#results])
            tx_success(context)
        end
    end

    return true
end

function plugin.installLocal(context, path)
    if not command_exists(context, REQUIRED_BINARY) then
        local message = "bal binary not available"
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end

    local local_path = trim(path)
    if local_path == "" or not local_path:match("%.bala$") then
        local message = "installLocal only supports .bala archives"
        tx_failed(context, message)
        emit_event(context, "failed", message)
        emit_event(context, "unavailable", { path = local_path, reason = "local-install-unsupported" })
        return false, message
    end

    local flags = collect_flags(context, {})
    local repository = flag_value(flags, "repository") or "local"
    begin_step(context, "Push Ballerina archive to local repository")
    local result = run_exec(context, build_push_local_command(local_path, repository))
    if result == nil or result.success ~= true then
        local message = trim((result and result.stderr) or (result and result.stdout) or "bal push failed")
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end

    local payload = {
        localTarget = true,
        path = local_path,
        repository = repository,
        packageType = "library",
    }
    emit_event(context, "installed", payload)
    tx_success(context)
    return true
end

function plugin.remove(context, packages)
    local request = read_field(context, "request") or {}
    packages = sequence_values(packages)
    if #packages == 0 then
        packages = sequence_values(read_field(request, "packages"))
    end
    local cached = scan_cached_packages()
    local removed = {}

    for _, pkg in ipairs(packages or {}) do
        local selector = package_selector(pkg)
        local wanted_name, wanted_version = parse_selector(selector)
        for _, item in ipairs(cached) do
            if item.name == wanted_name and (wanted_version == nil or wanted_version == "" or item.version == wanted_version) then
                local cache_path = read_field(item.extraFields, "cachePath")
                if trim(cache_path) ~= "" and remove_path(context, cache_path) then
                    local payload = {
                        name = item.name,
                        packageId = item.packageId,
                        version = item.version,
                        repository = item.repository,
                        packageType = "library",
                    }
                    removed[#removed + 1] = payload
                    emit_event(context, "deleted", payload)
                end
            end
        end
    end

    tx_success(context)
    return true
end

function plugin.update(context, packages)
    if not command_exists(context, REQUIRED_BINARY) then
        local message = "bal binary not available"
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end

    local request = read_field(context, "request") or {}
    packages = sequence_values(packages)
    if #packages == 0 then
        packages = sequence_values(read_field(request, "packages"))
    end

    local flags = collect_flags(context, packages)
    local repository = flag_value(flags, "repository")
    local updated = {}

    for _, pkg in ipairs(packages or {}) do
        local selector = package_selector(pkg)
        if selector ~= "" then
            begin_step(context, "Update Ballerina package " .. selector)
            local result = run_exec(context, build_pull_command(selector, repository))
            if result == nil or result.success ~= true then
                local message = trim((result and result.stderr) or (result and result.stdout) or "bal pull failed")
                tx_failed(context, message)
                emit_event(context, "failed", message)
                return false, message
            end
            local name, version = parse_selector(selector)
            local payload = {
                name = name,
                packageId = item_package_id(name, version),
                version = version,
                repository = repository ~= nil and repository or "central.ballerina.io",
                packageType = "library",
            }
            updated[#updated + 1] = payload
            emit_event(context, "updated", payload)
            tx_success(context)
        end
    end

    return true
end

function plugin.list(context)
    local items = scan_cached_packages()
    emit_event(context, "listed", items)
    return items
end

function plugin.outdated(context)
    if not command_exists(context, REQUIRED_BINARY) then
        log_warn(context, "bal binary not available; outdated returns empty list")
        emit_event(context, "outdated", {})
        return {}
    end

    local cached = scan_cached_packages()
    local newest_by_name = {}
    local outdated = {}
    for _, item in ipairs(cached) do
        if item.repository == "central.ballerina.io" then
            if newest_by_name[item.name] == nil or compare_versions(item.version, newest_by_name[item.name].version) > 0 then
                newest_by_name[item.name] = item
            end
        end
    end

    for name, item in pairs(newest_by_name) do
        local result = run_exec(context, build_search_command(name))
        if result ~= nil and result.success == true then
            local remote_items = parse_search_output(result.stdout)
            local newest_remote = nil
            for _, remote in ipairs(remote_items) do
                if remote.name == name then
                    if newest_remote == nil or compare_versions(remote.version, newest_remote.version) > 0 then
                        newest_remote = remote
                    end
                end
            end
            if newest_remote ~= nil and compare_versions(item.version, newest_remote.version) < 0 then
                local payload = merge_tables(item, {
                    latestVersion = newest_remote.version,
                    status = "outdated",
                })
                outdated[#outdated + 1] = payload
            end
        else
            log_warn(context, "failed to check latest version for " .. name)
        end
    end

    table.sort(outdated, function(left, right)
        return lower(left.name) < lower(right.name)
    end)
    emit_event(context, "outdated", outdated)
    return outdated
end

function plugin.search(context, prompt)
    if not command_exists(context, REQUIRED_BINARY) then
        local message = "bal binary not available"
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end
    local query = trim(prompt or read_field(read_field(context, "request") or {}, "prompt") or "")
    if query == "" then
        emit_event(context, "searched", {})
        return {}
    end
    local result = run_exec(context, build_search_command(query))
    if result == nil or result.success ~= true then
        local message = trim((result and result.stderr) or (result and result.stdout) or "bal search failed")
        tx_failed(context, message)
        emit_event(context, "failed", message)
        return false, message
    end
    local items = parse_search_output(result.stdout)
    emit_event(context, "searched", items)
    return items
end

function plugin.info(context, name)
    local prompt = trim(name or read_field(read_field(context, "request") or {}, "prompt") or "")
    local selector, explicit_version = parse_selector(prompt)
    local items = scan_cached_packages()
    local cached_match = nil

    for _, item in ipairs(items) do
        if item.name == selector and (explicit_version == nil or explicit_version == "" or item.version == explicit_version) then
            if cached_match == nil or compare_versions(item.version, cached_match.version) > 0 then
                cached_match = item
            end
        end
    end

    if cached_match ~= nil then
        emit_event(context, "informed", cached_match)
        return cached_match
    end

    if not command_exists(context, REQUIRED_BINARY) then
        emit_event(context, "informed", {})
        return {}
    end

    local search_items = plugin.search(context, selector)
    local exact = nil
    for _, item in ipairs(search_items or {}) do
        if item.name == selector and (explicit_version == nil or explicit_version == "" or item.version == explicit_version) then
            exact = item
            break
        end
    end
    if exact == nil and #search_items > 0 then
        exact = search_items[1]
    end
    local result_item = exact ~= nil and exact or {}
    emit_event(context, "informed", result_item)
    return result_item
end

function plugin.shutdown()
    return true
end

return plugin
