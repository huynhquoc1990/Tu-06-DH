Api_01_limits = 11

local https = require("socket.https")
local ltn12 = require("ltn12")
local json = require("json") -- hoặc "cjson" nếu bạn cài cjson

-- Hàm gọi API POST JSON
function call_api(param)
    local url = "https://scansia.ddns.net:8001/api/Electric/GetInfoTable"
    local body = json.encode(param)  -- chuỗi hoặc table

    local response_body = {}

    local res, code, headers, status = https.request{
        url = url,
        method = "POST",
        headers = {
            ["Content-Type"] = "application/json",
            ["Content-Length"] = tostring(#body)
        },
        source = ltn12.source.string(body),
        sink = ltn12.sink.table(response_body),
        protocol = "tlsv1_2"   -- bắt buộc nếu server yêu cầu TLS 1.2
    }

    if not res then
        return nil, "Request failed"
    end

    return table.concat(response_body), code, headers, status
end


-- Hàm kiểm tra kết nối Internet
function isInternetConnected()
    local socket = require("socket")
    local host = "8.8.8.8" -- Google DNS server
    local port = 53 -- DNS port
    local conn_timeout = 3 -- 3 giây timeout

    local client = socket.tcp()
    client:settimeout(conn_timeout)

    local success, err = client:connect(host, port)
    if success then
        client:close()
        return true
    else
        print("Không có kết nối Internet: " .. tostring(err))
        return false
    end
end


function ABC_loop()
    --~ print_debug(1) -- Xóa print_debug nếu không được định nghĩa
    
    local sBoardType, sMachineID, sImageList = we_bas_getmachineinfo()

    local result, code = call_api(sMachineID)
    
    print(type(code))
    print(type(result))
    print("HTTP Code:", code)
    print("Response:", result)
    
    local tableR = nil
    if result and #result > 0 then
        local success, decoded_data = pcall(json.decode, result)
        if success then
            tableR = decoded_data
            print("Type of tableR:", type(tableR))
            if type(tableR) == "table" and #tableR > 0 then
                print("Duyệt qua các phần tử của mảng:")
                local index = 7001
                for i, item in ipairs(tableR) do
                    we_bas_setstring("@W_0#HAW"..(index-1), item.IdItem, 10)
                    index = index + 10
                end
            else
                print("Parsed result is not a table or is empty.")
            end
        else
            print("Error decoding JSON:", decoded_data)
        end
    else
        print("API response is empty or nil, cannot decode JSON.")
    end
    
    
end
