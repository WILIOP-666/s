local config = require("src/ReplicatedStorage/TebakYukSystem/Config_Module")

local totalWords = 0
for category, words in pairs(config.Word_Database) do
    totalWords = totalWords + #words
    print("Kategori " .. category .. " memiliki " .. #words .. " kata.")
end

print("Total kata di database: " .. totalWords)

if totalWords >= 200 then
    print("SUCCESS: Target 200 kata tercapai!")
else
    print("WARNING: Jumlah kata belum mencapai 200.")
end
