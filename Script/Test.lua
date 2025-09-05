function add(a, b)
    if type(a) ~= "number" or type(b) ~= "number" then
        error("Cả hai đối số phải là số.")
    end
    return a + b
end

-- Sử dụng safeCallm 

local index = 0

function generateAndSaveRandomFloats()
    math.randomseed(os.time()) -- Khởi tạo bộ tạo số ngẫu nhiên
    local randomFloats = {}
    for i = 1, 6000 do
        -- Tạo số thực ngẫu nhiên trong khoảng (0, 1)
        -- Có thể điều chỉnh khoảng giá trị nếu cần, ví dụ: math.random() * 100 để có số từ 0 đến 100
        randomFloats[i] = index
        we_bas_setdword("@W_0#HDW"..(i-1), randomFloats[i], 3)
    end
    index= index + 1

end

function  rebootHMI()
    we_bas_setint("@W_0#HSW24", 1, 3)
    
end

