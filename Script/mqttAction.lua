mqttAction_limits = 11

json = require("json")

local obj
local err

local currentMqttDeviceIndex = 1
local maxMqttDevices = 9 -- Giá trị mặc định, sẽ được cập nhật khi cần thiết

-- Biến để quản lý việc thử lại kết nối MQTT
local reconnect_attempts = 0
local last_connect_attempt_time = 0
local BASE_RECONNECT_DELAY = 5000 -- 5 giây

--Topic name to subscribed
local SUBSCRIBE_TOPIC = "testtopic/test/no1/7890"
local SUBSCRIBE_TOPIC_SETUP = "setup/device"

local IdHMI = we_bas_getint("@W_0#HAW10002")

--Topic name to be published 
local PUBLISH_TOPIC = "PushData/QA/"..IdHMI

-- Bảng cấu hình địa chỉ cho từng thiết bị
local deviceConfig = {
    [1] = { idAddr = "@W_0#HAW1000", baAddr = "@W_1#1:40", kwhAddr = "@W_0#HDW1106" },
    [2] = { idAddr = "@W_0#HAW1010", baAddr = "@W_1#2:40", kwhAddr = "@W_0#HDW1206" },
    [3] = { idAddr = "@W_0#HAW1020", baAddr = "@W_1#3:40", kwhAddr = "@W_0#HDW1306" },
    [4] = { idAddr = "@W_0#HAW1030", baAddr = "@W_1#4:40", kwhAddr = "@W_0#HDW1406" },
    [5] = { idAddr = "@W_0#HAW1040", baAddr = "@W_1#5:40", kwhAddr = "@W_0#HDW1506" },
    [6] = { idAddr = "@W_0#HAW1050", baAddr = "@W_1#6:40", kwhAddr = "@W_0#HDW1606" },
    [7] = { idAddr = "@W_0#HAW1060", baAddr = "@W_1#7:40", kwhAddr = "@W_0#HDW1706" },
    [8] = { idAddr = "@W_0#HAW1070", baAddr = "@W_1#8:40", kwhAddr = "@W_0#HDW1806" },
    [9] = { idAddr = "@W_0#HAW1080", baAddr = "@W_1#9:40", kwhAddr = "@W_0#HDW1906" },
}

-- Received message callback function
function mqtt_msg_callback(topic, msg)
    --~ print("topic:", topic)
    --~ print("msg:", msg)
    local objMsg = json.decode(msg)

end


-- Hàm làm tròn số thập phân
function round(num, decimals)
    local mult = 10^(decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

-- Function đọc dữ liệu từ một thiết bị
function readDeviceData(deviceId)
    local config = deviceConfig[deviceId]
    if not config then
        --~ print("Lỗi: Không tìm thấy cấu hình địa chỉ cho thiết bị " .. deviceId)
        return nil, nil, nil
    end

    local id = we_bas_getstring(config.idAddr, 7)
    local _Ba = we_bas_getdatas(config.baAddr, 29, 4, 0, 1)
    local Kwh = we_bas_getdatas(config.kwhAddr, 1, 3, 0, 1)
    return id, _Ba, Kwh
end

function errorHandler(err)
    -- kiem tra con o trang thai ket noi hay ko
    --~ mqtt_connect()
    local currentTime = os.time() * 1000 -- Lấy thời gian hiện tại theo ms
    if currentTime - last_connect_attempt_time > BASE_RECONNECT_DELAY * (2 ^ reconnect_attempts) then
        reconnect_attempts = reconnect_attempts + 1
        last_connect_attempt_time = currentTime
        mqtt_connect()
    end
end

function errorHandler2(err)
    -- kiem tra con o trang thai ket noi hay ko
    --~ mqtt_connect()
    --~ print("Ket Noi mqtt bi loi")
    local currentTime = os.time() * 1000 -- Lấy thời gian hiện tại theo ms
    if currentTime - last_connect_attempt_time > BASE_RECONNECT_DELAY * (2 ^ reconnect_attempts) then
        reconnect_attempts = reconnect_attempts + 1
        last_connect_attempt_time = currentTime
        mqtt_connect()
    end
end

-- Send data (upload to platform)
function send_data()

    --~ print("Da vao roi nhe")
    
    --~ maxMqttDevices = we_bas_getint("@W_0#HAW10000") -- Đã chuyển lên mqtt_init

    -- Chỉ gửi dữ liệu từ một thiết bị mỗi lần gọi send_data
    if currentMqttDeviceIndex <= maxMqttDevices then
        local id, _Ba, Kwh = readDeviceData(currentMqttDeviceIndex)
        
        -- Kiểm tra nếu bất kỳ lệnh đọc nào bị lỗi
        if _Ba == nil or Kwh == nil then
            currentMqttDeviceIndex = currentMqttDeviceIndex + 1
            --~ print("Lỗi: Không đọc được dữ liệu qua RS485 ở Id = " .. currentMqttDeviceIndex)
            obj:publish(PUBLISH_TOPIC, json.encode("Loi khong doc duoc du lieu qua RS485 o Id = " .. currentMqttDeviceIndex), 0, 0)
        else
            -- Gom toàn bộ 28 giá trị float vào baseData
            local baseData = {}
            for idx, v in pairs(_Ba) do
                baseData[idx] = v
            end
            
            -- Map dữ liệu vào pub_data
            local pub_data = {
                Id    = id,
                Ba    = baseData,           -- danh sách 28 giá trị float
                Kwh   = Kwh
            }
            currentMqttDeviceIndex = currentMqttDeviceIndex + 1
            -- Publish MQTT
            obj:publish(PUBLISH_TOPIC, json.encode(pub_data), 0, 0)
            return true
        end
    else
        currentMqttDeviceIndex = 1 -- Đặt lại về 1 khi đã đọc hết tất cả các thiết bị
        return true
    end
    return false
end

-- mqtt execution
function mqtt_loop()
    if obj then
        if obj:isconnected() then
            safeCall(send_data)
        else
            mqtt_connect()
        end
    else
        mqtt_init()
    end
end

-- connect to mqtt
function mqtt_connect()
    --~ print("mqtt connecting...")
    local stat, err = obj:connect(config)
    if stat == nil then
        --~ print("mqtt connect failed:", err)
        we_bas_setword("@W_0#HDW5100", 0) -- Ghi 0 nếu kết nối thất bại
        
        -- goi API de lay thong tin
        
        
    else
        --~ print("mqtt connected")
        obj:subscribe(SUBSCRIBE_TOPIC, 0)
        obj:subscribe(SUBSCRIBE_TOPIC_SETUP, 0)
        we_bas_setword("@W_0#HDW5100", 1) -- Ghi 1 nếu kết nối thành công
        reconnect_attempts = 0 -- Reset số lần thử lại khi kết nối thành công
        last_connect_attempt_time = 0
        ABC_loop()
        return false
    end
end


--initialize mqtt
function mqtt_init()
-- buoc1: Kiem tra iD co null hya ko o dia chi 5003
    local idClient = we_bas_getstring("@W_0#HAW7100", 30)
    
    if idClient == nil or #idClient == 0 then
        idClient = uuid()
        print(type(idClient) + " idClient:" + idClient)
        we_bas_setstring("@W_0#HAW7100", idClient)
    end

-- Buoc 2: Neu null thi khoi tao bang ham Uiii( tao chuoi ngau nhie)
-- Buoc 3: Luu lai id nay vao bo nho 5003
-- Buoc 4: Thuc hien viec ket noi

    print(string.format("mqtt init mqtt_url:%s mqtt_clientid:%s", URL, idClient))
    obj, err = mqtt.create(URL, idClient) -- create mqtt object,and declare it as a global variable
    if obj then
        obj:on("message", mqtt_msg_callback) -- Register a callback for receiving messages
        --~ print("mqtt init success")
        maxMqttDevices = we_bas_getint("@W_0#HAW10000") or 9 -- Lấy số lượng thiết bị thực tế hoặc mặc định là 9
        -- 
    else
        print("mqtt init failed:", err)
    end
end

