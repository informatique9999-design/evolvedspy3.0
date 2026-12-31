
local Logger = {}

Logger.History = {}
Logger.Changed = Instance.new("BindableEvent")

local MAX_HISTORY = 100

local function stringify(value)
    local kind = typeof(value)

    if kind == "Instance" then
        return value:GetFullName()
    elseif kind == "table" then
        local result = {}
        for k, v in pairs(value) do
            table.insert(result, tostring(k) .. " = " .. stringify(v))
        end
        return "{ " .. table.concat(result, ", ") .. " }"
    end

    return tostring(value)
end

function Logger.Invoke(remote, ...)
    assert(remote:IsA("RemoteFunction"), "RemoteFunction expected")

    local args = table.pack(...)
    local result = table.pack(pcall(function()
        return remote:InvokeServer(table.unpack(args, 1, args.n))
    end))

    local success = result[1]
    local response = success
        and table.pack(table.unpack(result, 2, result.n))
        or result[2]

    local entry = {
        Name = remote.Name,
        Path = remote:GetFullName(),
        Arguments = stringify(args),
        Response = stringify(response),
        Status = success and "Success" or "Error",
        Time = os.date("%H:%M:%S")
    }

    table.insert(Logger.History, 1, entry)

    if #Logger.History > MAX_HISTORY then
        table.remove(Logger.History)
    end

    Logger.Changed:Fire(entry)

    if not success then
        error(response, 2)
    end

    return table.unpack(response, 1, response.n)
end

function Logger.Clear()
    table.clear(Logger.History)
    Logger.Changed:Fire(nil)
end

return Logger
