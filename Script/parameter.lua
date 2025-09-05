parameter_limits = 11

config = {
    username = "qhu", -- account
    password = "T@nqu0c1",-- password
    keepalive = 100,-- set the Keepalive Interval to 100 seconds
    cleansession = 0 -- keep the session
}

URL = "tcp://103.57.221.161:1883"

-- Nhom dia chi dong ho Basic kieu float: 40 -->
BASIC_ADDR_RS485 = {
    Uan = 0,
    Ubn = 2,
    Ucn = 4,
    Uln = 6
    
}
-- quanr ly dia chi rs485
CLIENT_ADDR_RS485 = {}

-- Thong tin du lieu toan bo
TABLE_DATA = {
    1= {},
    2= {}
}
-- bien tong so luong dong ho
NUMS_DEVICE = 0
-- bien page hien tai

LOCAL_PAGE_CURRENT = 0
--~ CLIENT_ID = "igHMI" -- Khi khoi taoj, khoiss tao ra 1 lan, cac lan tiep theo, se doc lai id nay

--Generate UUID
function uuid()
    local seed = {'e','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f'}
    local tb = {}
    for i=1, 32 do
        table.insert(tb, seed[math.random(1,16)])
    end
    local sid=table.concat(tb)
    return string.format('%s',
        string.sub(sid,1,32)
    )
end

function genericErrorHandler(err_msg)
    print("ERROR: An error occurred: " .. tostring(err_msg))
    -- Có thể thêm logic ghi log vào file hoặc thanh ghi lỗi ở đây
    
    -- Lưu log lỗi vào file để có thể đọc được
    --~ local logFile = io.open("error_log.txt", "a")
    --~ if logFile then
        --~ logFile:write(os.date("[%Y-%m-%d %H:%M:%S] ") .. tostring(err_msg) .. "\n")
        --~ logFile:close()
    --~ else
        --~ print("Không thể mở file log để ghi lỗi.")
    --~ end
    return false -- Trả về false để chỉ ra rằng hoạt động không thành công
end

function safeCall(func, ...)
    local status, result = xpcall(func, genericErrorHandler, ...)
    return status, result
end