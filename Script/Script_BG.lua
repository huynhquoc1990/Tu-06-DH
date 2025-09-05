Script_BG_limits = 11

local currentDeviceIndex = 1
local maxDevices = 9 -- Giá trị mặc định, sẽ được cập nhật trong we_bg_init

-- Cache system configuration
local CACHE_TIMEOUT = 5000 -- 5 giây timeout cho cache
local CACHE_MAX_SIZE = 100 -- Tối đa 100 entries trong cache
local dataCache = {} -- Bảng lưu trữ cache
local cacheStats = {
    hits = 0,
    misses = 0,
    total_requests = 0
}

timer.create(0, 0, 1000, mqtt_loop)

function we_bg_init()
    -- Khởi tạo cache system
    initCache()
end

-- ==================== CACHE SYSTEM FUNCTIONS ====================

-- Khởi tạo cache system
function initCache()
    dataCache = {}
    cacheStats = {hits = 0, misses = 0, total_requests = 0}
    print("Cache system initialized")
end

-- Tạo cache key từ deviceId và register
function createCacheKey(deviceId, register)
    return "dev_" .. deviceId .. "_reg_" .. register
end

-- Kiểm tra cache có hợp lệ không
function isCacheValid(timestamp)
    local currentTime = os.time() * 1000 -- Convert to milliseconds
    return (currentTime - timestamp) < CACHE_TIMEOUT
end

-- Lấy dữ liệu từ cache
function getFromCache(deviceId, register)
    local key = createCacheKey(deviceId, register)
    local currentTime = os.time() * 1000
    
    cacheStats.total_requests = cacheStats.total_requests + 1
    
    if dataCache[key] and isCacheValid(dataCache[key].timestamp) then
        cacheStats.hits = cacheStats.hits + 1
        -- Cập nhật timestamp để extend cache life
        dataCache[key].timestamp = currentTime
        return dataCache[key].value, true -- true = cache hit
    else
        cacheStats.misses = cacheStats.misses + 1
        -- Xóa cache entry cũ nếu có
        if dataCache[key] then
            dataCache[key] = nil
        end
        return nil, false -- false = cache miss
    end
end

-- Lưu dữ liệu vào cache
function setToCache(deviceId, register, value)
    local key = createCacheKey(deviceId, register)
    local currentTime = os.time() * 1000
    
    -- Kiểm tra kích thước cache
    if getCacheSize() >= CACHE_MAX_SIZE then
        cleanupOldCache() -- Xóa cache cũ nếu đầy
    end
    
    dataCache[key] = {
        value = value,
        timestamp = currentTime,
        deviceId = deviceId,
        register = register
    }
end

-- Đếm số lượng entries trong cache
function getCacheSize()
    local count = 0
    for k, v in pairs(dataCache) do
        count = count + 1
    end
    return count
end

-- Xóa cache entries cũ
function cleanupOldCache()
    local currentTime = os.time() * 1000
    local oldestKey = nil
    local oldestTime = currentTime
    
    -- Tìm entry cũ nhất
    for key, entry in pairs(dataCache) do
        if entry.timestamp < oldestTime then
            oldestTime = entry.timestamp
            oldestKey = key
        end
    end
    
    -- Xóa entry cũ nhất
    if oldestKey then
        dataCache[oldestKey] = nil
        print("Cache cleanup: removed " .. oldestKey)
    end
end

-- Xóa cache cho một thiết bị cụ thể
function clearDeviceCache(deviceId)
    local keysToRemove = {}
    for key, entry in pairs(dataCache) do
        if entry.deviceId == deviceId then
            table.insert(keysToRemove, key)
        end
    end
    
    for _, key in ipairs(keysToRemove) do
        dataCache[key] = nil
    end
    
    print("Cleared cache for device " .. deviceId .. " (" .. #keysToRemove .. " entries)")
end

-- Xóa toàn bộ cache
function clearAllCache()
    dataCache = {}
    print("All cache cleared")
end

-- Lấy thống kê cache
function getCacheStats()
    local hitRate = 0
    if cacheStats.total_requests > 0 then
        hitRate = (cacheStats.hits / cacheStats.total_requests) * 100
    end
    
    return {
        hits = cacheStats.hits,
        misses = cacheStats.misses,
        total_requests = cacheStats.total_requests,
        hit_rate = hitRate,
        cache_size = getCacheSize()
    }
end

-- In thống kê cache (dùng để debug)
function printCacheStats()
    local stats = getCacheStats()
    print(string.format("Cache Stats - Hits: %d, Misses: %d, Hit Rate: %.1f%%, Size: %d", 
        stats.hits, stats.misses, stats.hit_rate, stats.cache_size))
end


function we_bg_poll()
    -- Đọc dữ liệu từ các thiết bị với cache
    if currentDeviceIndex <= maxDevices then
        readDeviceMain(currentDeviceIndex) -- Sử dụng function có cache
        currentDeviceIndex = currentDeviceIndex + 1
    else
        currentDeviceIndex = 1 -- Đặt lại về 1 khi đã đọc hết tất cả các thiết bị
    end
   
    -- Đọc dữ liệu chi tiết cho thiết bị được chọn
    local id = we_bas_getint("@W_0#HDW10001")
    if id <= maxDevices and id ~= nil then
        readDeviceDetail(id) -- Sử dụng function có cache
    end
    
    -- Cleanup cache định kỳ (mỗi 10 chu kỳ)
    if (currentDeviceIndex % 10) == 1 then
        periodicCacheCleanup()
    end
    
    -- In thống kê cache mỗi 60 chu kỳ (1 phút)
    if (currentDeviceIndex % 60) == 1 then
        printCacheStats()
    end
end

-- Bảng cấu hình địa chỉ đầy đủ cho từng thiết bị và từng thanh ghi để đọc Main
local deviceFullReadMainAddresses = {
    [1] = {
        kwh = "@W_1#1:4500", kw = "@W_1#1:430", Am = "@W_1#1:422",
        Pf = "@W_1#1:454", Hz = "@W_1#1:456",
        kwhDest = "@W_0#HDW1106", kwDest = "@W_0#HDW1130",
        amDest = "@W_0#HDW1122", pfDest = "@W_0#HDW1154", HzDest = "@W_0#HDW1156"
    },
    [2] = {
        kwh = "@W_1#2:4500", kw = "@W_1#2:430", Am = "@W_1#2:422",
        Pf = "@W_1#2:454", Hz = "@W_1#2:456",
        kwhDest = "@W_0#HDW1206", kwDest = "@W_0#HDW1230",
        amDest = "@W_0#HDW1222", pfDest = "@W_0#HDW1254", HzDest = "@W_0#HDW1256"
    },
    [3] = {
        kwh = "@W_1#3:4500", kw = "@W_1#3:430", Am = "@W_1#3:422",
        Pf = "@W_1#3:454", Hz = "@W_1#3:456",
        kwhDest = "@W_0#HDW1306", kwDest = "@W_0#HDW1330",
        amDest = "@W_0#HDW1322", pfDest = "@W_0#HDW1354", HzDest = "@W_0#HDW1356"
    },
    [4] = {
        kwh = "@W_1#4:4500", kw = "@W_1#4:430", Am = "@W_1#4:422",
        Pf = "@W_1#4:454", Hz = "@W_1#4:456",
        kwhDest = "@W_0#HDW1406", kwDest = "@W_0#HDW1430",
        amDest = "@W_0#HDW1422", pfDest = "@W_0#HDW1454", HzDest = "@W_0#HDW1456"
    },
    [5] = {
        kwh = "@W_1#5:4500", kw = "@W_1#5:430", Am = "@W_1#5:422",
        Pf = "@W_1#5:454", Hz = "@W_1#5:456",
        kwhDest = "@W_0#HDW1506", kwDest = "@W_0#HDW1530",
        amDest = "@W_0#HDW1522", pfDest = "@W_0#HDW1554", HzDest = "@W_0#HDW1556"
    },
    [6] = {
        kwh = "@W_1#6:4500", kw = "@W_1#6:430", Am = "@W_1#6:422",
        Pf = "@W_1#6:454", Hz = "@W_1#6:456",
        kwhDest = "@W_0#HDW1606", kwDest = "@W_0#HDW1630",
        amDest = "@W_0#HDW1622", pfDest = "@W_0#HDW1654", HzDest = "@W_0#HDW1656"
    },
    [7] = {
        kwh = "@W_1#7:4500", kw = "@W_1#7:430", Am = "@W_1#7:422",
        Pf = "@W_1#7:454", Hz = "@W_1#7:456",
        kwhDest = "@W_0#HDW1706", kwDest = "@W_0#HDW1730",
        amDest = "@W_0#HDW1722", pfDest = "@W_0#HDW1754", HzDest = "@W_0#HDW1756"
    },
    [8] = {
        kwh = "@W_1#8:4500", kw = "@W_1#8:430", Am = "@W_1#8:422",
        Pf = "@W_1#8:454", Hz = "@W_1#8:456",
        kwhDest = "@W_0#HDW1806", kwDest = "@W_0#HDW1830",
        amDest = "@W_0#HDW1822", pfDest = "@W_0#HDW1854", HzDest = "@W_0#HDW1856"
    },
    [9] = {
        kwh = "@W_1#9:4500", kw = "@W_1#9:430", Am = "@W_1#9:422",
        Pf = "@W_1#9:454", Hz = "@W_1#9:456",
        kwhDest = "@W_0#HDW1906", kwDest = "@W_0#HDW1930",
        amDest = "@W_0#HDW1922", pfDest = "@W_0#HDW1954", HzDest = "@W_0#HDW1956"
    }
}

local sourceBaseAddress = {
    [1] =   "@W_1#1:40",
    [2] =   "@W_1#2:40",
    [3] =   "@W_1#3:40",
    [4] =   "@W_1#4:40",
    [5] =   "@W_1#5:40",
    [6] =   "@W_1#6:40",
    [7] =   "@W_1#7:40",
    [8] =   "@W_1#8:40",
    [9] =   "@W_1#9:40"
}

-- ==================== CACHED DATA READING FUNCTIONS ====================

-- Function đọc dữ liệu với cache cho một register cụ thể
function readCachedRegister(deviceId, register, address, dataType)
    -- Thử lấy từ cache trước
    local cachedValue, isHit = getFromCache(deviceId, register)
    
    if isHit then
        -- Cache hit - trả về dữ liệu từ cache
        return cachedValue
    else
        -- Cache miss - đọc từ RS485
        local value = nil
        
        if dataType == "dword" then
            value = we_bas_getdword(address)
        elseif dataType == "float" then
            value = we_bas_getfloat(address)
        elseif dataType == "int" then
            value = we_bas_getint(address)
        elseif dataType == "word" then
            value = we_bas_getword(address)
        end
        
        -- Lưu vào cache nếu đọc thành công
        if value ~= nil then
            setToCache(deviceId, register, value)
        end
        
        return value
    end
end

-- Function chung để đọc dữ liệu từ một thiết bị (với cache)
function readDeviceMain(deviceId)
    local addresses = deviceFullReadMainAddresses[deviceId]
    if not addresses then
        --~ print("Lỗi: Không tìm thấy địa chỉ cấu hình để đọc Main cho thiết bị " .. deviceId)
        return 0
    end
    
    -- Đọc dữ liệu từ thiết bị với cache
    local kwh = readCachedRegister(deviceId, "kwh", addresses.kwh, "dword")
    local kw = readCachedRegister(deviceId, "kw", addresses.kw, "float")
    local Am = readCachedRegister(deviceId, "Am", addresses.Am, "float")
    local Pf = readCachedRegister(deviceId, "Pf", addresses.Pf, "float")
    local Hz = readCachedRegister(deviceId, "Hz", addresses.Hz, "float")
    
    -- Kiểm tra dữ liệu và ghi vào thanh ghi đích
    if kwh ~= nil then we_bas_setdword(addresses.kwhDest, kwh) end
    if kw ~= nil then we_bas_setfloat(addresses.kwDest, kw) end
    if Am ~= nil then we_bas_setfloat(addresses.amDest, Am) end
    if Pf ~= nil then we_bas_setfloat(addresses.pfDest, Pf) end
    if Hz ~= nil then we_bas_setfloat(addresses.HzDest, Hz) end
    
end

-- Function đọc dữ liệu chi tiết với cache
function readDeviceDetailCached(deviceId, startRegister, length)
    local cacheKey = "detail_" .. deviceId .. "_" .. startRegister .. "_" .. length
    local cachedData, isHit = getFromCache(deviceId, cacheKey)
    
    if isHit then
        -- Cache hit - trả về dữ liệu từ cache
        return cachedData
    else
        -- Cache miss - đọc từ RS485
        local sourceAddr = "@W_1#" .. deviceId .. ":" .. startRegister
        local data = we_bas_getdatas(sourceAddr, length, 4, 0, 1)
        
        -- Lưu vào cache nếu đọc thành công
        if data then
            setToCache(deviceId, cacheKey, data)
        end
        
        return data
    end
end

-- Function chung để đọc dữ liệu chi tiết từ một thiết bị (với cache)
function readDeviceDetail(deviceId)
    -- Sử dụng cache để đọc dữ liệu chi tiết
    local _Ba = readDeviceDetailCached(deviceId, 40, 29)
    
    -- Ghi dữ liệu từ _Ba vào các thanh ghi HDW_0#HDW0 trở đi
    if _Ba then
        we_bas_setdatas("@W_0#HDW0", _Ba, 29, 4, 0, 1) -- Ghi toàn bộ khối float
    end
end

-- ==================== CACHE MANAGEMENT FUNCTIONS ====================

-- Function để force refresh cache cho một thiết bị (khi cần dữ liệu mới nhất)
function forceRefreshDeviceCache(deviceId)
    clearDeviceCache(deviceId)
    print("Force refreshed cache for device " .. deviceId)
end

-- Function để kiểm tra và cleanup cache định kỳ
function periodicCacheCleanup()
    local currentTime = os.time() * 1000
    local expiredKeys = {}
    
    -- Tìm các cache entries đã hết hạn
    for key, entry in pairs(dataCache) do
        if not isCacheValid(entry.timestamp) then
            table.insert(expiredKeys, key)
        end
    end
    
    -- Xóa các entries đã hết hạn
    for _, key in ipairs(expiredKeys) do
        dataCache[key] = nil
    end
    
    if #expiredKeys > 0 then
        print("Periodic cleanup: removed " .. #expiredKeys .. " expired cache entries")
    end
end

-- Function để lấy thông tin chi tiết về cache
function getDetailedCacheInfo()
    local deviceStats = {}
    local currentTime = os.time() * 1000
    
    -- Thống kê theo từng thiết bị
    for key, entry in pairs(dataCache) do
        local deviceId = entry.deviceId
        if not deviceStats[deviceId] then
            deviceStats[deviceId] = {
                count = 0,
                oldest_entry = currentTime,
                newest_entry = 0
            }
        end
        
        deviceStats[deviceId].count = deviceStats[deviceId].count + 1
        if entry.timestamp < deviceStats[deviceId].oldest_entry then
            deviceStats[deviceId].oldest_entry = entry.timestamp
        end
        if entry.timestamp > deviceStats[deviceId].newest_entry then
            deviceStats[deviceId].newest_entry = entry.timestamp
        end
    end
    
    return deviceStats
end

-- Function để in thông tin chi tiết cache (debug)
function printDetailedCacheInfo()
print_debug(1)
    local deviceStats = getDetailedCacheInfo()
    local overallStats = getCacheStats()
    
    print("=== DETAILED CACHE INFO ===")
    print(string.format("Overall: %d entries, Hit Rate: %.1f%%", 
        overallStats.cache_size, overallStats.hit_rate))
    
    for deviceId, stats in pairs(deviceStats) do
        local age_oldest = (os.time() * 1000 - stats.oldest_entry) / 1000
        local age_newest = (os.time() * 1000 - stats.newest_entry) / 1000
        print(string.format("Device %d: %d entries, oldest: %.1fs, newest: %.1fs", 
            deviceId, stats.count, age_oldest, age_newest))
    end
    print("==========================")
end


