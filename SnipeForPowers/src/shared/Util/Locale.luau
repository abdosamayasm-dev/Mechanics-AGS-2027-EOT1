--!strict
-- Localisation layer. English text is the key, so an untranslated line always still reads correctly.
-- To add Arabic: fill `ar` (a starter set is included) and set `Locale.set("ar")` from the settings menu.
local tables: { [string]: { [string]: string } } = {
	en = {},
	ar = {
		["Powers"] = "القوى",
		["Quests"] = "المهام",
		["Travel"] = "السفر",
		["Settings"] = "الإعدادات",
		["Sanctuary"] = "الملاذ",
		["Home"] = "البيت",
		["Arena"] = "الحلبة",
		["Gun Shop"] = "متجر البنادق",
		["Workshop"] = "الورشة",
		["Fusion Lab"] = "معمل الدمج",
		["Power Atlas"] = "أطلس القوى",
		["Equip"] = "تجهيز",
		["Buy"] = "شراء",
		["Claim"] = "استلام",
		["Close"] = "إغلاق",
	},
}
local current = "en"
local Locale = {}
function Locale.set(lang: string)
	if tables[lang] then current = lang end
end
function Locale.get(): string return current end
function Locale.t(text: string): string return tables[current][text] or text end
return Locale
