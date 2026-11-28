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

local win = VavilonUI.CreateWindow({
    Title = "Vavilon",
    ToggleKey = "RightShift",
})

-- Основная вкладка
local main = win:AddTab("Main")

-- пример своих настроек:
local mySpeed = 16
main:AddSection("Мои настройки")
main:AddSlider("Скорость", 16, 100, 1, 16, function(v)
    mySpeed = v
end)
main:AddToggle("Включить мою функцию", false, function(v)
    print("Функция:", v)  -- тут твой код вкл/выкл
end)
main:AddKeybind("Клавиша функции", "G", function(key)
    print("Назначена клавиша:", key)
end)
main:AddDropdown("Режим", { "Режим 1", "Режим 2", "Режим 3" }, "Режим 1", function(v)
    print("Режим:", v)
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
