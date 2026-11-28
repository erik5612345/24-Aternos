--!nolint
-- =============================================================
--  Example.lua — пример использования VavilonUI
--  Все колбэки здесь просто выводят значения в консоль.
--  Подставь в них свою логику.
-- =============================================================

local VavilonUI = loadstring(readfile("VavilonUI.lua"))()

local win = VavilonUI.CreateWindow({
    Title = "My UI",
    ToggleKey = "RightShift",
    Size = Vector2.new(660, 460),
})

local main = win:AddTab("Main")
local visual = win:AddTab("Visuals")
local themeTab = win:AddTab("Theme")
win:EnableConfigs()

-- Main
main:AddSection("Example section")
main:AddToggle("Some Feature", false, function(v)
    print("Some Feature:", v)
    -- твой код включения/выключения здесь
end)

main:AddSlider("Some Value", 0, 100, 1, 50, function(v)
    print("Some Value:", v)
end)

main:AddDropdown("Mode", { "A", "B", "C" }, "A", function(v)
    print("Mode:", v)
end)

main:AddKeybind("Feature Key", "G", function(key)
    print("Bound to:", key)
end)

main:AddButton("Do Something", function()
    print("Button pressed")
end)

main:AddInput("Custom text", "type here...", "", function(text)
    print("Input:", text)
end)

main:AddColor("Accent color", "#78B4F0", function(hex)
    print("Color:", hex)
end)

-- Visuals: пример FPS-дисплея (легитимная фича)
do
    local RunService = game:GetService("RunService")
    local frames, elapsed = 0, 0
    local fpsLabel = visual:AddLabel("FPS: --", 24)

    visual:AddToggle("Show FPS", true, function(v)
        print("Show FPS:", v)
    end)

    RunService.RenderStepped:Connect(function(dt)
        frames = frames + 1
        elapsed = elapsed + dt
        if elapsed >= 0.5 then
            fpsLabel.SetText("FPS: " .. tostring(math.round(frames / elapsed)))
            frames = 0
            elapsed = 0
        end
    end)
end

-- Theme: выбор темы кнопками
do
    themeTab:AddSection("Pick a theme")
    for _, name in ipairs(VavilonUI:GetThemeList()) do
        themeTab:AddButton(name, function()
            VavilonUI.SetTheme(name)
        end)
    end
end
