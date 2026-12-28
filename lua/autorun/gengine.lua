if SERVER then resource.AddFile("materials/libnya/library_logo.png") end
SH = SH or {}
SH.Engine = SH.Engine or {}
print("[gengine] Loaded Main Core")
if SERVER then
    AddCSLuaFile("gengine/particles/sh_particles.lua")
    AddCSLuaFile("gengine/particles/cl_particles.lua")
    AddCSLuaFile("gengine/particles/effects/cl_sparks.lua")
    AddCSLuaFile("gengine/particles/effects/cl_smoke.lua")
    AddCSLuaFile("gengine/particles/effects/cl_fire.lua")
end

include("gengine/particles/sh_particles.lua")
if SERVER then
    include("gengine/particles/sv_particles.lua")
else
    include("gengine/particles/cl_particles.lua")
end

local function add_filessh(dir)
    local files, folders = file.Find(dir .. "*", "LUA")
    for _, file_name in pairs(files) do
        if SERVER then AddCSLuaFile(dir .. file_name) end
        include(dir .. file_name)
        print("[gengine] Shared: " .. dir .. file_name)
    end

    for _, folder_name in pairs(folders) do
        add_filessh(dir .. folder_name .. "/")
    end
end

local function add_filessv(dir)
    local files, folders = file.Find(dir .. "*", "LUA")
    for _, file_name in pairs(files) do
        if SERVER then
            include(dir .. file_name)
            print("[gengine] Server: " .. dir .. file_name)
        end
    end

    for _, folder_name in pairs(folders) do
        add_filessv(dir .. folder_name .. "/")
    end
end

local function add_files(dir)
    local files, folders = file.Find(dir .. "*", "LUA")
    for _, file_name in pairs(files) do
        if SERVER then AddCSLuaFile(dir .. file_name) end
        if CLIENT then
            include(dir .. file_name)
            print("[gengine] Client: " .. dir .. file_name)
        end
    end

    for _, folder_name in pairs(folders) do
        add_files(dir .. folder_name .. "/")
    end
end

add_filessv("gengine/server/")
add_filessh("gengine/shared/")
add_files("gengine/core/")
add_files("gengine/ui/")