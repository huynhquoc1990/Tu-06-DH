Script_Screen_limits = 11

local maxDevices = 9 -- Khai báo biến toàn cục cho maxDevices
-- 1. Declare modules

function we_scr_init_0()
    maxDevices = we_bas_getint("@W_0#HAW10000") or 9 -- Lấy số lượng thiết bị thực tế hoặc mặc định là 9
end

function we_scr_poll_0()

end

function we_scr_poll_21()
    -- đọc dữ liệu khi màn hình setup mở lên
    local id = we_bas_getint("@W_0#HDW10001")
    if id <= maxDevices and id ~= nil then
        readDeviceSetup(id)
    end
end

function we_scr_close_0()
    
end
