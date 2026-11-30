local function dumpLiveSkinData()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer
    local character = player and player.Character
    local backpack = player and player:FindFirstChildOfClass("Backpack")
    local lines = {}
    local seenRoots = {}

    local function add(value)
        lines[#lines + 1] = tostring(value)
    end

    local function safeGet(callback, fallback)
        local ok, value = pcall(callback)
        if ok then return value end
        return fallback
    end

    local function pathOf(inst)
        return safeGet(function()
            return inst:GetFullName()
        end, inst.Name)
    end

    local function cfOf(cf)
        local values = { cf:GetComponents() }
        for i, value in ipairs(values) do
            values[i] = string.format("%.6f", value)
        end
        return "[" .. table.concat(values, ", ") .. "]"
    end

    local function vecOf(v)
        return string.format("(%.6f, %.6f, %.6f)", v.X, v.Y, v.Z)
    end

    local function valueOf(v)
        if typeof(v) == "Instance" then
            return pathOf(v)
        elseif typeof(v) == "CFrame" then
            return cfOf(v)
        elseif typeof(v) == "Vector3" or typeof(v) == "Vector2" then
            return vecOf(v)
        elseif typeof(v) == "Color3" then
            return string.format("(%.6f, %.6f, %.6f)", v.R, v.G, v.B)
        end
        return tostring(v)
    end

    local function referencePart(root)
        if root:IsA("BasePart") then return root end
        for _, name in ipairs({ "Handle", "Default", "RootPart", "Handle.R" }) do
            local candidate = root:FindFirstChild(name, true)
            if candidate and candidate:IsA("BasePart") then return candidate end
        end
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("BasePart") then return inst end
        end
        return nil
    end

    local function details(inst, reference)
        local result = {}

        if inst:IsA("BasePart") then
            result[#result + 1] = "Size=" .. vecOf(inst.Size)
            result[#result + 1] = "CFrame=" .. cfOf(inst.CFrame)
            if reference then
                result[#result + 1] = "RelativeToReference=" .. cfOf(reference.CFrame:ToObjectSpace(inst.CFrame))
            end
            result[#result + 1] = "Anchored=" .. tostring(inst.Anchored)
            result[#result + 1] = "CanCollide=" .. tostring(inst.CanCollide)
            result[#result + 1] = "Transparency=" .. string.format("%.4f", inst.Transparency)
            if inst:IsA("MeshPart") then
                result[#result + 1] = "MeshId=" .. tostring(inst.MeshId)
                result[#result + 1] = "TextureID=" .. tostring(inst.TextureID)
            end
        elseif inst:IsA("Bone") then
            result[#result + 1] = "CFrame=" .. cfOf(inst.CFrame)
            result[#result + 1] = "Transform=" .. cfOf(inst.Transform)
            result[#result + 1] = "WorldCFrame=" .. cfOf(inst.WorldCFrame)
        elseif inst:IsA("Attachment") then
            result[#result + 1] = "CFrame=" .. cfOf(inst.CFrame)
            result[#result + 1] = "WorldCFrame=" .. cfOf(inst.WorldCFrame)
            if reference then
                result[#result + 1] = "RelativeToReference=" .. cfOf(reference.CFrame:ToObjectSpace(inst.WorldCFrame))
            end
        elseif inst:IsA("JointInstance") then
            local p0, p1 = inst.Part0, inst.Part1
            result[#result + 1] = "Part0=" .. (p0 and pathOf(p0) or "nil")
            result[#result + 1] = "Part1=" .. (p1 and pathOf(p1) or "nil")
            result[#result + 1] = "C0=" .. cfOf(inst.C0)
            result[#result + 1] = "C1=" .. cfOf(inst.C1)
            if inst:IsA("Motor6D") then
                result[#result + 1] = "Transform=" .. cfOf(inst.Transform)
            end
            if p0 and p1 then
                local expected = p0.CFrame * inst.C0
                if inst:IsA("Motor6D") then expected = expected * inst.Transform end
                result[#result + 1] = "JointResidual=" .. cfOf(expected:ToObjectSpace(p1.CFrame * inst.C1))
            end
        elseif inst:IsA("WeldConstraint") then
            local p0, p1 = inst.Part0, inst.Part1
            result[#result + 1] = "Part0=" .. (p0 and pathOf(p0) or "nil")
            result[#result + 1] = "Part1=" .. (p1 and pathOf(p1) or "nil")
            if p0 and p1 then
                result[#result + 1] = "Part0ToPart1=" .. cfOf(p0.CFrame:ToObjectSpace(p1.CFrame))
            end
        elseif inst:IsA("Animation") then
            result[#result + 1] = "AnimationId=" .. tostring(inst.AnimationId)
        elseif inst:IsA("Sound") then
            result[#result + 1] = "SoundId=" .. tostring(inst.SoundId)
            result[#result + 1] = "Volume=" .. tostring(inst.Volume)
            result[#result + 1] = "PlaybackSpeed=" .. tostring(inst.PlaybackSpeed)
            result[#result + 1] = "Looped=" .. tostring(inst.Looped)
        elseif inst:IsA("SpecialMesh") then
            result[#result + 1] = "MeshId=" .. tostring(inst.MeshId)
            result[#result + 1] = "TextureId=" .. tostring(inst.TextureId)
            result[#result + 1] = "Scale=" .. vecOf(inst.Scale)
            result[#result + 1] = "Offset=" .. vecOf(inst.Offset)
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            result[#result + 1] = "Texture=" .. tostring(inst.Texture)
        elseif inst:IsA("SurfaceAppearance") then
            result[#result + 1] = "ColorMap=" .. tostring(inst.ColorMap)
            result[#result + 1] = "NormalMap=" .. tostring(inst.NormalMap)
            result[#result + 1] = "RoughnessMap=" .. tostring(inst.RoughnessMap)
            result[#result + 1] = "MetalnessMap=" .. tostring(inst.MetalnessMap)
        elseif inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") then
            result[#result + 1] = "Texture=" .. tostring(inst.Texture)
            if inst:IsA("ParticleEmitter") then
                result[#result + 1] = "Enabled=" .. tostring(inst.Enabled)
                result[#result + 1] = "Rate=" .. tostring(inst.Rate)
            end
        elseif inst:IsA("Constraint") then
            local attachment0 = safeGet(function() return inst.Attachment0 end, nil)
            local attachment1 = safeGet(function() return inst.Attachment1 end, nil)
            result[#result + 1] = "Attachment0=" .. (attachment0 and pathOf(attachment0) or "nil")
            result[#result + 1] = "Attachment1=" .. (attachment1 and pathOf(attachment1) or "nil")
            result[#result + 1] = "Enabled=" .. tostring(safeGet(function() return inst.Enabled end, "unavailable"))
        elseif inst:IsA("Tool") then
            result[#result + 1] = "Grip=" .. cfOf(inst.Grip)
            result[#result + 1] = "RequiresHandle=" .. tostring(inst.RequiresHandle)
        elseif inst:IsA("Model") then
            result[#result + 1] = "Pivot=" .. cfOf(inst:GetPivot())
            result[#result + 1] = "PrimaryPart=" .. (inst.PrimaryPart and pathOf(inst.PrimaryPart) or "nil")
        elseif inst:IsA("ValueBase") then
            result[#result + 1] = "Value=" .. valueOf(inst.Value)
        elseif inst:IsA("BaseScript") then
            result[#result + 1] = "Disabled=" .. tostring(inst.Disabled)
            result[#result + 1] = "RunContext=" .. safeGet(function() return inst.RunContext.Name end, "unavailable")
        end

        local attributes = safeGet(function() return inst:GetAttributes() end, {})
        for key, value in pairs(attributes) do
            result[#result + 1] = "Attribute[" .. tostring(key) .."]=" .. valueOf(value)
        end

        return #result > 0 and (" " .. table.concat(result, " ")) or ""
    end

    local function scanTree(label, root)
        if not root or seenRoots[root] then return end
        seenRoots[root] = true
        local ref = referencePart(root)
        add("")
        add("===== " .. label .. " =====")
        add("Root=" .. pathOf(root) .. " Class=" .. root.ClassName)
        add("ReferencePart=" .. (ref and pathOf(ref) or "nil"))
        local rootDetails = safeGet(function() return details(root, ref) end, " (properties unavailable)")
        add(root.Name .. " [" .. root.ClassName .. "]" .. rootDetails)

        local function walk(parent, depth)
            local children = parent:GetChildren()
            table.sort(children, function(a, b)
                if a.ClassName == b.ClassName then return a.Name < b.Name end
                return a.ClassName < b.ClassName
            end)
            for _, child in ipairs(children) do
                local childDetails = safeGet(function() return details(child, ref) end, " (properties unavailable)")
                add(string.rep("  ", depth) .. child.Name .. " [" .. child.ClassName .. "]" .. childDetails)
                walk(child, depth + 1)
            end
        end

        walk(root, 1)

        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("Animator") then
                for _, track in ipairs(safeGet(function() return inst:GetPlayingAnimationTracks() end, {})) do
                    local animation = track.Animation
                    add("PLAYING_TRACK " .. pathOf(inst)
                        .. " Name=" .. tostring(track.Name)
                        .. " AnimationId=" .. (animation and tostring(animation.AnimationId) or "nil")
                        .. " IsPlaying=" .. tostring(track.IsPlaying)
                        .. " Looped=" .. tostring(track.Looped)
                        .. " Priority=" .. tostring(track.Priority)
                        .. " Speed=" .. tostring(track.Speed)
                        .. " TimePosition=" .. tostring(track.TimePosition))
                end
            end
        end
    end

    add("LIVE ROBLOX SKIN / WEAPON DATA")
    add("PlaceId=" .. tostring(game.PlaceId) .. " JobId=" .. tostring(game.JobId))
    add("Player=" .. (player and player.Name or "LocalPlayer unavailable"))
    add("Character=" .. (character and pathOf(character) or "not found"))

    local skinModules = ReplicatedStorage:FindFirstChild("SkinModules")
    local skinAssets = ReplicatedStorage:FindFirstChild("SkinAssets")
    scanTree("ReplicatedStorage.SkinModules", skinModules)
    scanTree("ReplicatedStorage.SkinAssets", skinAssets)
    scanTree("LocalPlayer.Character", character)
    scanTree("LocalPlayer.Backpack", backpack)

    if character then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                add("EQUIPPED_TOOL=" .. pathOf(child))
            end
        end
    end

    local report = table.concat(lines, "\n")
    local copied = false
    if type(setclipboard) == "function" then
        copied = pcall(setclipboard, report)
    end

    if copied then
        print("[Live Skin Dumper] Copied " .. #report .. " characters. Paste the report back here.")
    else
        print("[Live Skin Dumper] Clipboard unavailable; printing report in chunks. Characters=" .. #report)
        local chunkSize = 3500
        for startIndex = 1, #report, chunkSize do
            print(report:sub(startIndex, startIndex + chunkSize - 1))
        end
    end

    return report
end

_G.dumpLiveSkinData = dumpLiveSkinData
dumpLiveSkinData()
