-- Light Hub • Murder Mystery 2 (Single-Fetch Bundled Loader)
local _u = "https://raw.githubusercontent.com/adoptmegingerbreadofficiall-gif/LightHub/main/mm2/bundle.txt"
local _req = (typeof(request) == "function" and request) or (typeof(http_request) == "function" and http_request) or (syn and syn.request)
local _raw
if _req then
    local _ok, _res = pcall(_req, { Url = _u, Method = "GET" })
    if _ok and type(_res) == "table" and type(_res.Body) == "string" and #_res.Body > 100 then
        _raw = _res.Body
    end
end
if not _raw then
    _raw = game:HttpGet(_u)
end
local _sep = "--@@LH_PART@@--"
local _pos = 1
while true do
    local _a, _b = string.find(_raw, _sep, _pos, true)
    local _part = _a and string.sub(_raw, _pos, _a - 1) or string.sub(_raw, _pos)
    if _part and #_part > 20 then
        local _fn, _err = loadstring(_part)
        if not _fn then
            error("[Light Hub MM2] Part error: " .. tostring(_err))
        end
        _fn()
        task.wait(0.03)
    end
    if not _a then break end
    _pos = _b + 1
end
