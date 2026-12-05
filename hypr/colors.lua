-- Tokyo Night palette
local M = {
    bg       = "1a1b26",
    bg_dark  = "16161e",
    bg_hl    = "292e42",
    black    = "414868",
    comment  = "565f89",
    fg       = "c0caf5",
    fg_dark  = "a9b1d6",
    blue     = "7aa2f7",
    cyan     = "7dcfff",
    blue1    = "2ac3de",
    magenta  = "bb9af7",
    purple   = "9d7cd8",
    orange   = "ff9e64",
    yellow   = "e0af68",
    green    = "9ece6a",
    teal     = "1abc9c",
    red      = "f7768e",
}

function M.rgba(hex, alpha) return "rgba(" .. hex .. (alpha or "ff") .. ")" end

return M
