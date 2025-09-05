
-- Bảng cấu hình địa chỉ đầy đủ cho từng thiết bị và từng thanh ghi
local deviceFullAddresses = {
    [1] = {
        mode = "@W_1#1:46020", caucPf = "@W_1#1:46021", Ia_Polarity = "@W_1#1:46023",
        Ib_Polarity = "@W_1#1:46024", Ic_Polarity = "@W_1#1:46025",
        PT_F = "@W_1#1:46000", PT_S = "@W_1#1:46002", CT_F = "@W_1#1:46004",
        CT_S = "@W_1#1:46006"
    },
    [2] = {
        mode = "@W_1#2:46020", caucPf = "@W_1#2:46021", Ia_Polarity = "@W_1#2:46023",
        Ib_Polarity = "@W_1#2:46024", Ic_Polarity = "@W_1#2:46025",
        PT_F = "@W_1#2:46000", PT_S = "@W_1#2:46002", CT_F = "@W_1#2:46004",
        CT_S = "@W_1#2:46006"
    },
    [3] = {
        mode = "@W_1#3:46020", caucPf = "@W_1#3:46021", Ia_Polarity = "@W_1#3:46023",
        Ib_Polarity = "@W_1#3:46024", Ic_Polarity = "@W_1#3:46025",
        PT_F = "@W_1#3:46000", PT_S = "@W_1#3:46002", CT_F = "@W_1#3:46004",
        CT_S = "@W_1#3:46006"
    },
    [4] = {
        mode = "@W_1#4:46020", caucPf = "@W_1#4:46021", Ia_Polarity = "@W_1#4:46023",
        Ib_Polarity = "@W_1#4:46024", Ic_Polarity = "@W_1#4:46025",
        PT_F = "@W_1#4:46000", PT_S = "@W_1#4:46002", CT_F = "@W_1#4:46004",
        CT_S = "@W_1#4:46006"
    },
    [5] = {
        mode = "@W_1#5:46020", caucPf = "@W_1#5:46021", Ia_Polarity = "@W_1#5:46023",
        Ib_Polarity = "@W_1#5:46024", Ic_Polarity = "@W_1#5:46025",
        PT_F = "@W_1#5:46000", PT_S = "@W_1#5:46002", CT_F = "@W_1#5:46004",
        CT_S = "@W_1#5:46006"
    },
    [6] = {
        mode = "@W_1#6:46020", caucPf = "@W_1#6:46021", Ia_Polarity = "@W_1#6:46023",
        Ib_Polarity = "@W_1#6:46024", Ic_Polarity = "@W_1#6:46025",
        PT_F = "@W_1#6:46000", PT_S = "@W_1#6:46002", CT_F = "@W_1#6:46004",
        CT_S = "@W_1#6:46006"
    },
    [7] = {
        mode = "@W_1#7:46020", caucPf = "@W_1#7:46021", Ia_Polarity = "@W_1#7:46023",
        Ib_Polarity = "@W_1#7:46024", Ic_Polarity = "@W_1#7:46025",
        PT_F = "@W_1#7:46000", PT_S = "@W_1#7:46002", CT_F = "@W_1#7:46004",
        CT_S = "@W_1#7:46006"
    },
    [8] = {
        mode = "@W_1#8:46020", caucPf = "@W_1#8:46021", Ia_Polarity = "@W_1#8:46023",
        Ib_Polarity = "@W_1#8:46024", Ic_Polarity = "@W_1#8:46025",
        PT_F = "@W_1#8:46000", PT_S = "@W_1#8:46002", CT_F = "@W_1#8:46004",
        CT_S = "@W_1#8:46006"
    },
    [9] = {
        mode = "@W_1#9:46020", caucPf = "@W_1#9:46021", Ia_Polarity = "@W_1#9:46023",
        Ib_Polarity = "@W_1#9:46024", Ic_Polarity = "@W_1#9:46025",
        PT_F = "@W_1#9:46000", PT_S = "@W_1#9:46002", CT_F = "@W_1#9:46004",
        CT_S = "@W_1#9:46006"
    }
}

-- Function chung để đọc setup từ một thiết bị cụ thể
function readDeviceSetup(deviceId)
    -- Lấy các địa chỉ đầy đủ từ bảng cấu hình
    local addresses = deviceFullAddresses[deviceId]
    if not addresses then
        -- print("Lỗi: Không tìm thấy địa chỉ cấu hình cho thiết bị " .. deviceId)
        return
    end

    -- Bảng cấu hình cho tham số thứ 2 của mode (get và set)
    local modeParam = 1 -- Mặc định là 1
    if deviceId == 1 then
        modeParam = 0
    end
    
    -- Đọc các giá trị word
    local mode = we_bas_getword(addresses.mode, modeParam)
    local caucPf = we_bas_getword(addresses.caucPf, 1)
    local Ia_Polarity = we_bas_getword(addresses.Ia_Polarity, 1)
    local Ib_Polarity = we_bas_getword(addresses.Ib_Polarity, 1)
    local Ic_Polarity = we_bas_getword(addresses.Ic_Polarity, 1)

    
    
    -- Đọc các giá trị double
    local PT_F = we_bas_getdouble(addresses.PT_F, 1)
    local PT_S = we_bas_getdouble(addresses.PT_S, 1)
    local CT_F = we_bas_getdouble(addresses.CT_F, 1)
    local CT_S = we_bas_getdouble(addresses.CT_S, 1)
    
    -- Ghi các giá trị double ra thanh ghi cố định
    if PT_F ~= nil then we_bas_setdouble("@W_0#HDW6000", PT_F, 1) end
    if PT_S ~= nil then we_bas_setdouble("@W_0#HDW6002", PT_S, 1) end
    if CT_F ~= nil then we_bas_setdouble("@W_0#HDW6004", CT_F, 1) end
    if CT_S ~= nil then we_bas_setdouble("@W_0#HDW6006", CT_S, 1) end
    
    -- Ghi các giá trị word ra thanh ghi cố định
    if mode ~= nil then we_bas_setword("@W_0#HDW6020", mode, modeParam) end
    if caucPf ~= nil then we_bas_setword("@W_0#HDW6021", caucPf, 1) end
    if Ia_Polarity ~= nil then we_bas_setword("@W_0#HDW6023", Ia_Polarity, 1) end
    if Ib_Polarity ~= nil then we_bas_setword("@W_0#HDW6024", Ib_Polarity, 1) end
    if Ic_Polarity ~= nil then we_bas_setword("@W_0#HDW6025", Ic_Polarity, 1) end
end


