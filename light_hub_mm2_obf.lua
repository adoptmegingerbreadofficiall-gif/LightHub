-- Light Hub • Murder Mystery 2 (GitHub Loader)
local _b = "https://raw.githubusercontent.com/adoptmegingerbreadofficiall-gif/LightHub/main/mm2/mm2_"
for _i = 1, 18 do
    local _raw = game:HttpGet(_b .. _i .. ".lua")
    local _fn, _err = loadstring(_raw)
    if not _fn then
        error("[Light Hub MM2] Part " .. _i .. " error: " .. tostring(_err))
    end
    _fn()
end
