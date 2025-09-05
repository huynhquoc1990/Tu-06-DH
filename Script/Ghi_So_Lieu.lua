Ghi_So_Lieu_limits = 11

-- Bảng cấu hình địa chỉ đầy đủ cho từng thiết bị và từng thanh ghi để ghi
local deviceFullWriteAddresses = {
    [1] = {
        PhaC = "@W_1#1:46025", PhaB = "@W_1#1:46024", PhaA = "@W_1#1:46023",
        PF = "@W_1#1:46021", DauDay = "@W_1#1:46020",
        PT_P = "@W_1#1:46000", PT_S = "@W_1#1:46002", CT_P = "@W_1#1:46004",
        CT_S = "@W_1#1:46006"
    },
    [2] = {
        PhaC = "@W_1#2:46025", PhaB = "@W_1#2:46024", PhaA = "@W_1#2:46023",
        PF = "@W_1#2:46021", DauDay = "@W_1#2:46020",
        PT_P = "@W_1#2:46000", PT_S = "@W_1#2:46002", CT_P = "@W_1#2:46004",
        CT_S = "@W_1#2:46006"
    },
    [3] = {
        PhaC = "@W_1#3:46025", PhaB = "@W_1#3:46024", PhaA = "@W_1#3:46023",
        PF = "@W_1#3:46021", DauDay = "@W_1#3:46020",
        PT_P = "@W_1#3:46000", PT_S = "@W_1#3:46002", CT_P = "@W_1#3:46004",
        CT_S = "@W_1#3:46006"
    },
    [4] = {
        PhaC = "@W_1#4:46025", PhaB = "@W_1#4:46024", PhaA = "@W_1#4:46023",
        PF = "@W_1#4:46021", DauDay = "@W_1#4:46020",
        PT_P = "@W_1#4:46000", PT_S = "@W_1#4:46002", CT_P = "@W_1#4:46004",
        CT_S = "@W_1#4:46006"
    },
    [5] = {
        PhaC = "@W_1#5:46025", PhaB = "@W_1#5:46024", PhaA = "@W_1#5:46023",
        PF = "@W_1#5:46021", DauDay = "@W_1#5:46020",
        PT_P = "@W_1#5:46000", PT_S = "@W_1#5:46002", CT_P = "@W_1#5:46004",
        CT_S = "@W_1#5:46006"
    },
    [6] = {
        PhaC = "@W_1#6:46025", PhaB = "@W_1#6:46024", PhaA = "@W_1#6:46023",
        PF = "@W_1#6:46021", DauDay = "@W_1#6:46020",
        PT_P = "@W_1#6:46000", PT_S = "@W_1#6:46002", CT_P = "@W_1#6:46004",
        CT_S = "@W_1#6:46006"
    },
    [7] = {
        PhaC = "@W_1#7:46025", PhaB = "@W_1#7:46024", PhaA = "@W_1#7:46023",
        PF = "@W_1#7:46021", DauDay = "@W_1#7:46020",
        PT_P = "@W_1#7:46000", PT_S = "@W_1#7:46002", CT_P = "@W_1#7:46004",
        CT_S = "@W_1#7:46006"
    },
    [8] = {
        PhaC = "@W_1#8:46025", PhaB = "@W_1#8:46024", PhaA = "@W_1#8:46023",
        PF = "@W_1#8:46021", DauDay = "@W_1#8:46020",
        PT_P = "@W_1#8:46000", PT_S = "@W_1#8:46002", CT_P = "@W_1#8:46004",
        CT_S = "@W_1#8:46006"
    },
    [9] = {
        PhaC = "@W_1#9:46025", PhaB = "@W_1#9:46024", PhaA = "@W_1#9:46023",
        PF = "@W_1#9:46021", DauDay = "@W_1#9:46020",
        PT_P = "@W_1#9:46000", PT_S = "@W_1#9:46002", CT_P = "@W_1#9:46004",
        CT_S = "@W_1#9:46006"
    }
}

local currentWriteDeviceId = nil -- Biến cục bộ để lưu trữ ID thiết bị hiện tại

-- Function để cập nhật ID thiết bị hiện tại
function updateWriteDeviceId()
    currentWriteDeviceId = we_bas_getint("@W_0#HDW10001")
end

-- Function chung để ghi dữ liệu vào thiết bị
function writeToDevice(deviceId, registerKey, value, isBlockMove, sourceAddr, blockSize)
    local success, result = safeCall(function()
        local id = deviceId or currentWriteDeviceId
        if id == nil then
            id = we_bas_getint("@W_0#HDW10001")
        end

        local addresses = deviceFullWriteAddresses[id]
        if not addresses then
            print("Lỗi: Không tìm thấy địa chỉ cấu hình để ghi cho thiết bị " .. id)
            return false
        end
        
        local targetAddr = addresses[registerKey]
        if not targetAddr then
            print("Lỗi: Không tìm thấy địa chỉ thanh ghi " .. registerKey .. " cho thiết bị " .. id)
            return false
        end
        
        if isBlockMove then
            we_bas_bmov(targetAddr, sourceAddr, blockSize)
        else
            we_bas_setint(targetAddr, value, 1)
        end
        return true
    end)
    
    if not success then
        print("Ghi dữ liệu vào thiết bị thất bại: " .. tostring(result))
        -- Có thể thêm logic xử lý lỗi cụ thể hơn ở đây
    end
end

function DaoCucTinhPhaC()
    -- local id = we_bas_getint("@W_0#HDW10001") -- Sử dụng currentWriteDeviceId đã được cập nhật
    local value = we_bas_getint("@W_0#HAW16")
    writeToDevice(nil, "PhaC", value, false)
end 

function DaoCucTinhPhaB()
    -- local id = we_bas_getint("@W_0#HDW10001")
    local value = we_bas_getint("@W_0#HAW14")
    writeToDevice(nil, "PhaB", value, false)
end 

function DaoCucTinhPhaA()
    -- local id = we_bas_getint("@W_0#HDW10001")
    local value = we_bas_getint("@W_0#HAW12")
    writeToDevice(nil, "PhaA", value, false)
end 

function Caculator_PF()
    -- local id = we_bas_getint("@W_0#HDW10001")
    local value = we_bas_getint("@W_0#HAW8")
    writeToDevice(nil, "PF", value, false)
end   

function SoDoDauDay()
    -- local id = we_bas_getint("@W_0#HDW10001")
    local value = we_bas_getint("@W_0#HAW10")
    writeToDevice(nil, "DauDay", value, false)
end   

function SoDoPT_P()
    -- local id = we_bas_getint("@W_0#HDW10001")
    writeToDevice(nil, "PT_P", nil, true, "@W_0#HAW0", 2)
end  

function SoDoPT_S()
    -- local id = we_bas_getint("@W_0#HDW10001")
    writeToDevice(nil, "PT_S", nil, true, "@W_0#HAW2", 2)
end  

function SoDoCT_P()
    -- local id = we_bas_getint("@W_0#HDW10001")
    writeToDevice(nil, "CT_P", nil, true, "@W_0#HAW4", 2)
end  

function SoDoCT_S()
    -- local id = we_bas_getint("@W_0#HDW10001")
    writeToDevice(nil, "CT_S", nil, true, "@W_0#HAW6", 2)
end  
