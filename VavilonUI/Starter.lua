--!nolint
-- =============================================================
--  Starter.lua — готовый код окна для VavilonUI
--
--  КАК ИСПОЛЬЗОВАТЬ:
--  В редакторе LuaProtect код библиотеки (VavilonUI.lua) и этот
--  блок идут ОДНИМ файлом: сначала вся библиотека, затем этот код.
--  Перед этим блоком удали последнюю строку библиотеки
--  "return VavilonUI" (return завершает скрипт, после него код
--  не выполняется).
-- =============================================================

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local win = VavilonUI.CreateWindow({
    Title = "Vavilon",
    ToggleKey = "RightShift",
})

-- Основная вкладка
local main = win:AddTab("Main")

-- =============================================================
--  Твои настройки: держи их в одной таблице
-- =============================================================
local My = {
    FeatureEnabled = false,
    FeatureValue = 50,
    FeatureKey = "G",
    FeatureMode = "Режим 1",
}

-- Toggle: v = true/false
main:AddToggle("Включить мою функцию", My.FeatureEnabled, function(v)
    My.FeatureEnabled = v
end)

-- Slider: v = число
main:AddSlider("Значение функции", 16, 100, 1, My.FeatureValue, function(v)
    My.FeatureValue = v
end)

-- Keybind: key = имя клавиши ("G", "Q", "LeftShift"...)
-- Само нажатие обрабатывать нужно самому (см. InputBegan ниже)
main:AddKeybind("Клавиша функции", My.FeatureKey, function(key)
    My.FeatureKey = key
end)

-- Dropdown: v = выбранный вариант
main:AddDropdown("Режим", { "Режим 1", "Режим 2", "Режим 3" }, My.FeatureMode, function(v)
    My.FeatureMode = v
end)

-- Нажатие назначенной клавиши (переключает функцию)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.Keyboard
        and input.KeyCode.Name == My.FeatureKey then
        My.FeatureEnabled = not My.FeatureEnabled
        print("Функция переключена:", My.FeatureEnabled)
    end
end)

-- Логика функции: обычный цикл, читающий таблицу My
RunService.Heartbeat:Connect(function()
    if My.FeatureEnabled then
        -- твой код здесь; значения бери из My.FeatureValue / My.FeatureMode
    end
end)

-- Вкладка с темами (все 15 тем)
local themeTab = win:AddTab("Theme")
themeTab:AddSection("Выбери тему")
for _, name in ipairs(VavilonUI:GetThemeList()) do
    themeTab:AddButton(name, function()
        VavilonUI.SetTheme(name)
    end)
end

-- Вкладка конфигов (автоматически сохраняет/загружает все контролы)
win:EnableConfigs()

-- =============================================================
--  OnSet: срабатывает при ЛЮБОМ изменении контрола, включая
--  загрузку конфига (обычный callback — только при клике).
--  Используй, если переменную нужно синхронизировать из конфига:
--
--  local el = main:AddToggle("X", false, nil)
--  el.OnSet = function(v) My.FeatureEnabled = v end
-- =============================================================
