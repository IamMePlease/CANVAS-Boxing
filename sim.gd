class_name Sim
extends RefCounted
## CANVAS core simulation. Pure logic, no UI. All names/values original.

# All 17 classic men's divisions plus Bridgerweight (224lb) as the 18th,
# sitting between Cruiserweight and Heavyweight.
const DIVISIONS := ["Minimumweight","Light Flyweight","Flyweight","Super Flyweight","Bantamweight","Super Bantamweight","Featherweight","Super Featherweight","Lightweight","Super Lightweight","Welterweight","Super Welterweight","Middleweight","Super Middleweight","Light Heavyweight","Cruiserweight","Bridgerweight","Heavyweight"]
const DIV_LIMITS_LB := [105, 108, 112, 115, 118, 122, 126, 130, 135, 140, 147, 154, 160, 168, 175, 200, 224, 0]
const DIV_LIMITS := [47.6, 49.0, 50.8, 52.2, 53.5, 55.3, 57.2, 59.0, 61.2, 63.5, 66.7, 69.9, 72.6, 76.2, 79.4, 90.7, 101.6, 999.0] # kg upper limit
# v3.1 rich divisions: 100-200 men per class like real boxing (~2,165 men).
const DIV_POOL := [100, 105, 110, 115, 120, 125, 130, 130, 140, 140, 140, 135, 130, 125, 120, 110, 100, 120]
const WOMEN_POOL := [64, 64, 68, 68, 72, 72, 76, 76, 80, 80, 80, 76, 72, 68, 64, 56, 48, 56]
const OLD_DIV_MAP := [2, 4, 6, 8, 10, 12, 14, 17] # pre-1.7 eight divisions -> new indices
const CIRCUITS := ["Regional", "National", "Continental", "World"]
const ERAS := ["1970-1979", "1980-1989", "1990-1999", "2000-2010", "2011-2020", "2020-2026"]
const ERA_RANGES := {"1970-1979": [1970, 1979], "1980-1989": [1980, 1989], "1990-1999": [1990, 1999],
	"2000-2010": [2000, 2010], "2011-2020": [2011, 2020], "2020-2026": [2020, 2026]}
const RealData := preload("res://real_boxers.gd")
const WomenData := preload("res://women_boxers.gd")
const HistoryData := preload("res://history_fights.gd")
# Nations real boxers come from that the generated name pool does not cover.
const EXTRA_FLAGS := {"Swedish": "🇸🇪", "Danish": "🇩🇰", "Norwegian": "🇳🇴", "Finnish": "🇫🇮",
	"Romanian": "🇷🇴", "Bulgarian": "🇧🇬", "Serbian": "🇷🇸", "Croatian": "🇭🇷", "Hungarian": "🇭🇺",
	"Czech": "🇨🇿", "Slovak": "🇸🇰", "Armenian": "🇦🇲", "Georgian": "🇬🇪", "Azerbaijani": "🇦🇿",
	"Belarusian": "🇧🇾", "Lithuanian": "🇱🇹", "Latvian": "🇱🇻", "Estonian": "🇪🇪", "Portuguese": "🇵🇹",
	"Belgian": "🇧🇪", "Dutch": "🇳🇱", "Swiss": "🇨🇭", "Austrian": "🇦🇹", "New Zealander": "🇳🇿",
	"Samoan": "🇼🇸", "Tongan": "🇹🇴", "Cameroonian": "🇨🇲", "Kenyan": "🇰🇪", "Tanzanian": "🇹🇿",
	"Ugandan": "🇺🇬", "Zambian": "🇿🇲", "Zimbabwean": "🇿🇼", "Moroccan": "🇲🇦", "Algerian": "🇩🇿",
	"Tunisian": "🇹🇳", "Iraqi": "🇮🇶", "Iranian": "🇮🇷", "Afghan": "🇦🇫", "Mongolian": "🇲🇳",
	"Chinese": "🇨🇳", "Vietnamese": "🇻🇳", "Malaysian": "🇲🇾", "Sri Lankan": "🇱🇰", "Nepalese": "🇳🇵",
	"Peruvian": "🇵🇪", "Chilean": "🇨🇱", "Ecuadorian": "🇪🇨", "Uruguayan": "🇺🇾", "Paraguayan": "🇵🇾",
	"Bolivian": "🇧🇴", "Guatemalan": "🇬🇹", "Honduran": "🇭🇳", "Salvadoran": "🇸🇻", "Costa Rican": "🇨🇷",
	"Haitian": "🇭🇹", "Bahamian": "🇧🇸", "Trinidadian": "🇹🇹", "Guyanese": "🇬🇾", "Surinamese": "🇸🇷",
	"North Korean": "🇰🇵", "Cambodian": "🇰🇭", "Laotian": "🇱🇦", "Myanmar": "🇲🇲", "Kyrgyz": "🇰🇬",
	"Tajik": "🇹🇯", "Turkmen": "🇹🇲", "Moldovan": "🇲🇩", "Montenegrin": "🇲🇪", "Macedonian": "🇲🇰",
	"Bosnian": "🇧🇦", "Slovenian": "🇸🇮", "Icelandic": "🇮🇸", "Maltese": "🇲🇹", "Cypriot": "🇨🇾",
	"Israeli": "🇮🇱", "Lebanese": "🇱🇧", "Syrian": "🇸🇾", "Jordanian": "🇯🇴", "Yemeni": "🇾🇪",
	"Senegalese": "🇸🇳", "Malian": "🇲🇱", "Ivorian": "🇨🇮", "Ethiopian": "🇪🇹", "Eritrean": "🇪🇷",
	"Mozambican": "🇲🇿", "Namibian": "🇳🇦", "Botswanan": "🇧🇼", "Fijian": "🇫🇯", "Papua New Guinean": "🇵🇬",
	"Gabonese": "🇬🇦", "Malawian": "🇲🇼"}
const EXTRA_REGION := {"Swedish": "Western Europe", "Danish": "Western Europe", "Norwegian": "Western Europe",
	"Finnish": "Western Europe", "Portuguese": "Western Europe", "Belgian": "Western Europe",
	"Dutch": "Western Europe", "Swiss": "Western Europe", "Austrian": "Western Europe",
	"Icelandic": "Western Europe", "Maltese": "Western Europe",
	"Romanian": "Eastern Europe", "Bulgarian": "Eastern Europe", "Serbian": "Eastern Europe",
	"Croatian": "Eastern Europe", "Hungarian": "Eastern Europe", "Czech": "Eastern Europe",
	"Slovak": "Eastern Europe", "Belarusian": "Eastern Europe", "Lithuanian": "Eastern Europe",
	"Latvian": "Eastern Europe", "Estonian": "Eastern Europe", "Moldovan": "Eastern Europe",
	"Montenegrin": "Eastern Europe", "Macedonian": "Eastern Europe", "Bosnian": "Eastern Europe",
	"Slovenian": "Eastern Europe", "Armenian": "Eastern Europe", "Georgian": "Eastern Europe",
	"Azerbaijani": "Central Asia", "Kyrgyz": "Central Asia", "Tajik": "Central Asia", "Turkmen": "Central Asia",
	"Cypriot": "Greece & Balkans", "Israeli": "North Africa", "Lebanese": "North Africa",
	"Syrian": "North Africa", "Jordanian": "North Africa", "Yemeni": "North Africa",
	"Iraqi": "North Africa", "Iranian": "Central Asia", "Afghan": "Central Asia",
	"New Zealander": "Oceania", "Samoan": "Oceania", "Tongan": "Oceania", "Fijian": "Oceania",
	"Papua New Guinean": "Oceania", "Cameroonian": "West Africa", "Senegalese": "West Africa",
	"Malian": "West Africa", "Ivorian": "West Africa", "Kenyan": "Southern Africa",
	"Tanzanian": "Southern Africa", "Ugandan": "Southern Africa", "Zambian": "Southern Africa",
	"Zimbabwean": "Southern Africa", "Mozambican": "Southern Africa", "Namibian": "Southern Africa",
	"Botswanan": "Southern Africa", "Ethiopian": "Southern Africa", "Eritrean": "Southern Africa",
	"Gabonese": "West Africa", "Malawian": "Southern Africa",
	"Moroccan": "North Africa", "Algerian": "North Africa", "Tunisian": "North Africa",
	"Mongolian": "East Asia", "Chinese": "East Asia", "North Korean": "East Asia",
	"Vietnamese": "Southeast Asia", "Malaysian": "Southeast Asia", "Cambodian": "Southeast Asia",
	"Laotian": "Southeast Asia", "Myanmar": "Southeast Asia", "Sri Lankan": "South Asia",
	"Nepalese": "South Asia", "Peruvian": "Latin America", "Chilean": "Latin America",
	"Ecuadorian": "Latin America", "Uruguayan": "Latin America", "Paraguayan": "Latin America",
	"Bolivian": "Latin America", "Guatemalan": "Latin America", "Honduran": "Latin America",
	"Salvadoran": "Latin America", "Costa Rican": "Latin America", "Haitian": "Latin America",
	"Bahamian": "Latin America", "Trinidadian": "Latin America", "Guyanese": "Latin America",
	"Surinamese": "Latin America"}
const REGIONS := ["Greece & Balkans", "Britain & Ireland", "Western Europe", "Eastern Europe", "North America", "Latin America", "West Africa", "North Africa", "Southern Africa", "Central Asia", "South Asia", "East Asia", "Southeast Asia", "Oceania"]
const NATION_REGION := {
	"Greek": "Greece & Balkans", "Albanian": "Greece & Balkans", "Turkish": "Greece & Balkans",
	"British": "Britain & Ireland", "Irish": "Britain & Ireland",
	"German": "Western Europe", "French": "Western Europe", "Italian": "Western Europe", "Spanish": "Western Europe",
	"Ukrainian": "Eastern Europe", "Russian": "Eastern Europe", "Polish": "Eastern Europe",
	"American": "North America", "Canadian": "North America",
	"Mexican": "Latin America", "Cuban": "Latin America", "Brazilian": "Latin America", "Argentine": "Latin America",
	"Panamanian": "Latin America", "Puerto Rican": "Latin America", "Jamaican": "Latin America",
	"Venezuelan": "Latin America", "Dominican": "Latin America", "Colombian": "Latin America", "Nicaraguan": "Latin America",
	"Nigerian": "West Africa", "Ghanaian": "West Africa",
	"Egyptian": "North Africa",
	"South African": "Southern Africa", "Angolan": "Southern Africa", "Congolese": "Southern Africa",
	"Kazakh": "Central Asia", "Uzbek": "Central Asia",
	"Indian": "South Asia", "Pakistani": "South Asia",
	"Japanese": "East Asia", "South Korean": "East Asia",
	"Filipino": "Southeast Asia", "Thai": "Southeast Asia", "Indonesian": "Southeast Asia",
	"Australian": "Oceania"}
# Neighbouring regions a National/Continental fighter may travel to.
const REGION_NEIGHBOURS := {
	"Greece & Balkans": ["Western Europe", "Eastern Europe", "North Africa"],
	"Britain & Ireland": ["Western Europe", "North America"],
	"Western Europe": ["Britain & Ireland", "Greece & Balkans", "Eastern Europe", "North Africa"],
	"Eastern Europe": ["Greece & Balkans", "Western Europe", "Central Asia"],
	"North America": ["Latin America", "Britain & Ireland"],
	"Latin America": ["North America", "Western Europe"],
	"West Africa": ["North Africa", "Southern Africa", "Western Europe"],
	"North Africa": ["West Africa", "Greece & Balkans", "Western Europe"],
	"Southern Africa": ["West Africa"],
	"Central Asia": ["Eastern Europe", "South Asia"],
	"South Asia": ["Central Asia", "Southeast Asia"],
	"East Asia": ["Southeast Asia", "Oceania"],
	"Southeast Asia": ["East Asia", "South Asia", "Oceania"],
	"Oceania": ["East Asia", "Southeast Asia"]}
const REGION_VENUES := {
	"Greece & Balkans": [["Olympic Hall Athens", "Greek"], ["Kallithea Municipal Hall", "Greek"], ["Tirana Sports Palace", "Albanian"]],
	"Britain & Ireland": [["York Hall", "British"], ["Copper Box London", "British"], ["National Stadium Dublin", "Irish"]],
	"Western Europe": [["Westfalenhalle", "German"], ["Accor Arena Paris", "French"], ["Palasport Rome", "Italian"]],
	"Eastern Europe": [["Kyiv Sports Palace", "Ukrainian"], ["Atlas Arena Lodz", "Polish"], ["Moscow Arena", "Russian"]],
	"North America": [["Blue Horizon", "American"], ["2300 Arena", "American"], ["Foxwoods Resort Casino", "American"], ["Turning Stone Resort", "American"]],
	"Latin America": [["Arena Mexico", "Mexican"], ["Coliseo Roberto Duran", "Panamanian"], ["Estadio Luna Park", "Argentine"]],
	"West Africa": [["Bukom Boxing Arena", "Ghanaian"], ["Teslim Balogun Stadium", "Nigerian"]],
	"North Africa": [["Cairo Stadium Hall", "Egyptian"]],
	"Southern Africa": [["Emperors Palace", "South African"], ["Pavilhao da Cidadela", "Angolan"], ["Stade des Martyrs", "Congolese"]],
	"Central Asia": [["Almaty Arena", "Kazakh"], ["Tashkent Sports Hall", "Uzbek"]],
	"South Asia": [["Karachi Arena", "Pakistani"], ["Delhi Indoor Stadium", "Indian"]],
	"East Asia": [["Korakuen Hall", "Japanese"], ["Ryogoku Kokugikan", "Japanese"], ["Jangchung Arena", "South Korean"]],
	"Southeast Asia": [["Araneta Coliseum", "Filipino"], ["Rajadamnern Stadium", "Thai"], ["Istora Senayan", "Indonesian"]],
	"Oceania": [["ICC Sydney Theatre", "Australian"], ["Melbourne Pavilion", "Australian"]]}
const ATTRS := ["power","speed","chin","stamina","defence","ring_iq","aggression","jab","footwork","toughness"]
const PERSONALITY := ["aggression","discipline","confidence","loyalty","temper"]
const STYLES := ["Outboxer","Swarmer","Slugger","Boxer-Puncher","Counterpuncher"]
const NICKS := ["The Hammer","Silk","The Professor","No Mercy","The Surgeon","Iron","The Ghost","Dynamite","The Viper","Tank","The Artist","Bulldog","The Sniper","Chaos","The Wall","Lightning","The Professor","El Toro","The Cobra","Stone Hands"]
const TACTICS := ["Balanced","Pressure","Counter","Outside","Body Attack","All-Out Pace","Cover Up"]
## v3.9 fightplans: a full corner system rather than one tactic button.
const PLAN_STANCES := ["Natural", "Orthodox", "Southpaw", "Switch-hitter"]
const PLAN_RANGES := ["Long", "Mid", "Close", "Adaptive"]
const PLAN_MENTALITIES := ["Neutral", "Front Foot", "Back Foot", "Measured", "Relentless"]
const PLAN_CRISIS := ["Same Plan", "Clinch & Recover", "Cover & Counter", "Trade Through", "Retreat & Reset"]
const PLAN_ADVANTAGE := ["Same Plan", "Press the Finish", "Stay Disciplined", "Body Breakdown", "Head Hunt"]
const PLAN_CLINCH := ["Avoid", "Opportunistic", "Rest & Wrestle", "Smother & Maul"]
const PLAN_SHOTS := ["Balanced", "Jab Heavy", "Cross Heavy", "Hooks", "Uppercuts", "Combinations", "Single Shots"]
const PLAN_TEMPOS := ["Low", "Medium", "High", "Bursts"]
const PLAN_TARGETS := ["Balanced", "Head", "Body", "Cuts & Swelling"]
const PLAN_RESPONSES := ["Cover Up", "Clinch", "Counter", "Slip & Roll", "Step Off", "Trade"]
const PLAN_PRESETS := ["Balanced", "Outside Technician", "Inside Pressure", "Counterpuncher", "Body Snatcher", "Volume Storm", "Survival Shell", "Finisher"]
const TRAINING := ["Balanced","Power","Speed","Defence","Stamina","Ring IQ","Rest & Recover"]
const DIETS := ["Balanced","Bulk Up","Lean Cut","Premium Camp","Cheap & Cheerful","Strict Weight Cut"]
const OPINION_LABELS := {-2: "Negative", -1: "Slightly negative", 0: "Indifferent", 1: "Slightly positive", 2: "Positive"}
const BODIES := ["WCB", "GBA", "IBX", "WBX"]
const BODY_NAMES := {"WCB": "World Canvas Boxing", "GBA": "Global Boxing Alliance", "IBX": "International Boxing Xchange", "WBX": "World Boxing Xpress"}
const REGIONAL_BELTS := ["Regional", "Intercontinental"]
## v1.9 real world: internal belt codes stay stable for saves, labels go real
## in Real/Mixed careers. WCB=WBA, GBA=WBC, IBX=IBF (1983+), WBX=WBO (1988+),
## RING=The Ring championship, Regional=area title, Intercontinental=IBO.
const REAL_BODY_LABEL := {"WCB": "WBA", "GBA": "WBC", "IBX": "IBF", "WBX": "WBO", "RING": "The Ring", "Intercontinental": "IBO"}
const REAL_BODY_NAMES := {"WCB": "World Boxing Association", "GBA": "World Boxing Council", "IBX": "International Boxing Federation", "WBX": "World Boxing Organization", "RING": "The Ring Magazine championship", "Intercontinental": "International Boxing Organization"}
const REGION_TITLES := {"Greece & Balkans": "EBU", "Britain & Ireland": "British/Commonwealth", "Western Europe": "EBU", "Eastern Europe": "EBU", "North America": "NABF", "Latin America": "WBA Fedelatin", "West Africa": "ABU", "North Africa": "ABU", "Southern Africa": "ABU", "Central Asia": "PABA", "South Asia": "PABA", "East Asia": "OPBF", "Southeast Asia": "OPBF", "Oceania": "OPBF"}
## Real venues: name|nation|stars|from|to|city
const REAL_VENUES := [
["Madison Square Garden", "American", 5, 1968, 2100, "New York"], ["Caesars Palace", "American", 5, 1966, 2010, "Las Vegas"],
["MGM Grand Garden Arena", "American", 5, 1993, 2100, "Las Vegas"], ["T-Mobile Arena", "American", 5, 2016, 2100, "Las Vegas"],
["Mandalay Bay Events Center", "American", 5, 1999, 2100, "Las Vegas"], ["Thomas & Mack Center", "American", 4, 1983, 2100, "Las Vegas"],
["The Forum", "American", 4, 1967, 2100, "Inglewood"], ["Boardwalk Hall", "American", 4, 1929, 2100, "Atlantic City"],
["Barclays Center", "American", 4, 2012, 2100, "Brooklyn"], ["Staples Center", "American", 4, 1999, 2021, "Los Angeles"],
["Crypto.com Arena", "American", 4, 2021, 2100, "Los Angeles"], ["Alamodome", "American", 5, 1993, 2100, "San Antonio"],
["AT&T Stadium", "American", 5, 2009, 2100, "Arlington"], ["Yankee Stadium", "American", 5, 2009, 2100, "New York"],
["Wembley Stadium", "British", 5, 1923, 2100, "London"], ["The O2 Arena", "British", 5, 2007, 2100, "London"],
["Wembley Arena", "British", 4, 1934, 2100, "London"], ["York Hall", "British", 2, 1929, 2100, "London"],
["Copper Box Arena", "British", 3, 2011, 2100, "London"], ["Manchester Arena", "British", 4, 1995, 2100, "Manchester"],
["Millennium Stadium", "British", 5, 1999, 2100, "Cardiff"], ["National Stadium Dublin", "Irish", 3, 2010, 2100, "Dublin"],
["Olympic Hall Athens", "Greek", 3, 2004, 2100, "Athens"], ["SEF Stadium Piraeus", "Greek", 3, 1985, 2100, "Piraeus"],
["Westfalenhalle", "German", 4, 1952, 2100, "Dortmund"], ["Accor Arena Paris", "French", 4, 1984, 2100, "Paris"],
["Palasport Rome", "Italian", 3, 1960, 2100, "Rome"], ["Atlas Arena Lodz", "Polish", 3, 2009, 2100, "Lodz"],
["Kyiv Sports Palace", "Ukrainian", 3, 1960, 2100, "Kyiv"], ["Arena Mexico", "Mexican", 5, 1956, 2100, "Mexico City"],
["Estadio Azteca", "Mexican", 5, 1966, 2100, "Mexico City"], ["Coliseo Roberto Duran", "Panamanian", 3, 1970, 2100, "Panama City"],
["Estadio Luna Park", "Argentine", 4, 1932, 2100, "Buenos Aires"], ["Tokyo Dome", "Japanese", 5, 1988, 2100, "Tokyo"],
["Ryogoku Kokugikan", "Japanese", 4, 1985, 2100, "Tokyo"], ["Korakuen Hall", "Japanese", 3, 1962, 2100, "Tokyo"],
["Araneta Coliseum", "Filipino", 4, 1960, 2100, "Quezon City"], ["Rajadamnern Stadium", "Thai", 3, 1945, 2100, "Bangkok"],
["Emperors Palace", "South African", 3, 1998, 2100, "Kempton Park"], ["Bukom Boxing Arena", "Ghanaian", 2, 2016, 2100, "Accra"],
["Stade des Martyrs", "Congolese", 4, 1994, 2100, "Kinshasa"], ["Kingdom Arena", "Saudi Arabian", 5, 2023, 2100, "Riyadh"],
["ICC Sydney Theatre", "Australian", 3, 2016, 2100, "Sydney"], ["Suncorp Stadium", "Australian", 4, 1914, 2100, "Brisbane"]]
## Real referees: name|from|to|tendency (-1 lenient, 0 standard, 1 strict)
const REAL_REFEREES := [
["Ruby Goldstein", 1940, 1978, 0], ["Arthur Mercante Sr", 1954, 2001, 0], ["Mills Lane", 1964, 1998, 1],
["Richard Steele", 1970, 2014, 0], ["Joe Cortez", 1977, 2012, 0], ["Frank Cappuccino", 1980, 2008, -1],
["Steve Smoger", 1982, 2019, -1], ["Kenny Bayless", 1991, 2023, 0], ["Tony Weeks", 1994, 2100, -1],
["Jack Reiss", 1998, 2100, 0], ["Harvey Dock", 2002, 2100, 0], ["Robert Byrd", 2004, 2100, 1],
["Benjy Esteves Jr", 2008, 2100, 0], ["Howard Foster", 2000, 2100, 1], ["Victor Loughlin", 2005, 2100, 0],
["Giuseppe Quartarone", 2005, 2100, 1], ["Pawel Kardyni", 2008, 2100, 0], ["Mark Nelson", 1995, 2100, 1],
["Jay Nady", 1975, 2010, 1], ["Vic Drakulich", 1985, 2100, 0]]
## Real promoters: name|company|wealth|corruption|from|to
const REAL_PROMOTERS := [
["Don King", "Don King Productions", 300000000, 80, 1970, 2100], ["Bob Arum", "Top Rank", 280000000, 40, 1966, 2100],
["Mickey Duff", "Duff Promotions", 60000000, 35, 1956, 2000], ["Frank Warren", "Queensberry", 150000000, 30, 1980, 2100],
["Barry Hearn", "Matchroom", 120000000, 20, 1987, 2021], ["Eddie Hearn", "Matchroom", 200000000, 18, 2011, 2100],
["Oscar De La Hoya", "Golden Boy", 180000000, 30, 2002, 2100], ["Al Haymon", "PBC", 260000000, 35, 2013, 2100],
["Lou DiBella", "DiBella Entertainment", 70000000, 15, 2000, 2100], ["Kathy Duva", "Main Events", 60000000, 10, 1996, 2100],
["Wilfried Sauerland", "Sauerland Event", 90000000, 30, 1978, 2020], ["Akihiko Honda", "Teiken Promotions", 80000000, 8, 1970, 2100],
["Sampson Lewkowicz", "Sampson Boxing", 50000000, 25, 2000, 2100], ["Turki Alalshikh", "Riyadh Season", 900000000, 45, 2023, 2100],
["Cedric Kushner", "Cedric Kushner Promotions", 70000000, 45, 1985, 2015], ["Gary Shaw", "Gary Shaw Productions", 60000000, 35, 2002, 2018]]
const EXT_ATTRS := ["dexterity", "agility", "reflexes", "hand_speed", "strength", "cunning", "guarding", "cross", "hook", "uppercut"]
const PUNCHES := ["jab_l", "jab_r", "cross_l", "cross_r", "hook_l", "hook_r", "uppercut_l", "uppercut_r"]
const PUNCH_LABELS := {"jab_l": "Jabs (Left)", "jab_r": "Jabs (Right)", "cross_l": "Crosses (Left)", "cross_r": "Crosses (Right)", "hook_l": "Hooks (Left)", "hook_r": "Hooks (Right)", "uppercut_l": "Uppercuts (Left)", "uppercut_r": "Uppercuts (Right)"}
const VENUES := [["Caesar's Palace", "American", 5], ["The Garden Arena", "American", 5], ["Wembley Arena", "British", 5], ["Olympic Hall Athens", "Greek", 4], ["Arena Mexico", "Mexican", 5], ["Ryogoku Hall", "Japanese", 4], ["Mandalay Bay", "American", 5], ["Westfalenhalle", "German", 4], ["Accor Arena Paris", "French", 4], ["Copper Box London", "British", 3], ["York Hall", "British", 2], ["Blue Horizon", "American", 2], ["Korakuen Hall", "Japanese", 3], ["Dome City Hall", "American", 3], ["Casino Royale Ballroom", "French", 3], ["National Stadium Dublin", "Irish", 4]]
const CARD_NAMES := ["Fully Loaded", "Judgement Night", "No Retreat", "Bad Blood", "The Reckoning", "Kings Collide", "Unfinished Business", "Fight Night Live", "Collision Course", "All or Nothing", "The Main Event", "Rivalry Week"]

# Nation|flag|first names|surnames  (real-world name pools, culturally matched)
const NATION_DATA := [
"Greek|🇬🇷|Nikos,Giorgos,Dimitris,Kostas,Yannis,Stavros,Andreas,Christos,Panagiotis,Vasilis,Thanasis,Michalis,Petros,Spyros,Alexandros,Konstantinos|Papas,Kostas,Vlachos,Maris,Georgiou,Dimitriou,Ioannou,Christodoulou,Papadopoulos,Nikolaou,Antoniou,Stefanou,Makris,Karagiannis,Lazarou,Oikonomou",
"Albanian|🇦🇱|Arben,Luan,Dritan,Genti,Ilir,Besnik,Erion,Florian,Klodian,Ardit,Endrit,Shpetim,Valon,Agim,Fatmir,Blerim|Hoxha,Berisha,Krasniqi,Syla,Gashi,Kola,Shala,Bytyqi,Kelmendi,Morina,Hasani,Osmani,Rexhepi,Ahmeti,Selimi,Bajrami",
"British|🇬🇧|Jack,Tommy,Billy,Harry,Callum,Joshua,Luke,Connor,Daniel,James,Oliver,George,Alfie,Reece,Kyle,Dean|Doyle,Hart,Stone,Clarke,Wilson,Taylor,Brown,Walker,Wright,Thompson,White,Hughes,Edwards,Green,Hall,Wood",
"American|🇺🇸|Marcus,Andre,Darius,Jamal,Tyrone,DeAndre,Malik,Jordan,Tyler,Brandon,Caleb,Devin,Terence,Shakur,Keyshawn,Errol|Reed,Cole,Grant,Johnson,Williams,Brown,Jones,Miller,Davis,Wilson,Moore,Anderson,Thomas,Jackson,White,Harris",
"Mexican|🇲🇽|Diego,Carlos,Mateo,Rafael,Hugo,Saul,Julio,Marco,Emmanuel,Francisco,Alejandro,Roberto,Fernando,Osvaldo,Erik,Uriel|Vargas,Reyes,Ortiz,Mendez,Luna,Hernandez,Garcia,Martinez,Lopez,Gonzalez,Perez,Rodriguez,Sanchez,Ramirez,Torres,Flores",
"Japanese|🇯🇵|Kenji,Hiro,Satoshi,Naoya,Kazuto,Takuma,Junto,Ryosuke,Yuki,Daigo,Shingo,Kosei,Tomoya,Ryo,Seiya,Haruto|Tanaka,Sato,Nakamura,Yamamoto,Watanabe,Takahashi,Suzuki,Ito,Kobayashi,Kato,Yoshida,Yamada,Sasaki,Yamaguchi,Matsumoto,Inoue",
"Filipino|🇵🇭|Paolo,Ramon,Jun,Mark,Manny,Nonito,Johnriel,Pedro,Carlo,Jerwin,Donnie,Rey,Marlon,Jayson,Albert,Rene|Aquino,Santos,Cruz,Bautista,Ocampo,Garcia,Mendoza,Torres,Tomas,Andrada,Castillo,Flores,Villanueva,Ramos,Aquino,Navarro",
"Ukrainian|🇺🇦|Oleksandr,Ivan,Petro,Vasyl,Denys,Serhiy,Andriy,Mykola,Bogdan,Taras,Oleh,Vitaliy,Yuriy,Artem,Illia,Maksym|Koval,Bondar,Shevchenko,Melnyk,Kravchenko,Oliynyk,Shevchuk,Polishchuk,Boyko,Kovalenko,Tkachenko,Kravchuk,Kovalchuk,Savchenko,Rudenko,Marchenko",
"Russian|🇷🇺|Dmitri,Sergei,Artur,Alexander,Ivan,Nikolai,Pavel,Andrei,Mikhail,Vladimir,Alexei,Boris,Yuri,Grigory,Stanislav,Timur|Petrov,Ivanov,Smirnov,Kuznetsov,Popov,Vasiliev,Sokolov,Mikhailov,Novikov,Fedorov,Morozov,Volkov,Alexeev,Lebedev,Semenov,Egorov",
"Nigerian|🇳🇬|Tunde,Emeka,Olumide,Chidi,Obinna,Adewale,Babatunde,Ifeanyi,Oluwaseun,Chinedu,Segun,Tochukwu,Abdullah,Yusuf,Ibrahim,Musa|Adebayo,Okafor,Oyelaran,Adeyemi,Okonkwo,Eze,Onyema,Nwosu,Obi,Ajayi,Balogun,Ogunlesi,Adebola,Chukwu,Okoro,Bello",
"Cuban|🇨🇺|Yuri,Felix,Osvaldo,Guillermo,Yunior,Joel,Ernesto,Lazaro,Yordenis,Robinson,Andy,Frank,Luis,Julio,Yoel,Arlen|Herrera,Mesa,Casamayor,Ugas,Sanchez,Gomez,Diaz,Fernandez,Rodriguez,Gonzalez,Perez,Martinez,Lopez,Hernandez,Garcia,Martinez",
"Thai|🇹🇭|Somchai,Arthit,Niran,Wanheng,Chatchai,Srisaket,Amnat,Rungvisai,Knockout,Suriyan,Panomroonglek,Pongsaklek,Wisit,Thammanoon,Sitthisak,Chainoi|Chaiyarat,Boonmee,Sukprasert,Petchmanee,Wangek,Rungvisai,Saengmanee,Thongchai,Srisai,Kaewmanee,Phongsai,Chaiyaphum,Somporn,Thana,Kiatisak,Rungruang",
"German|🇩🇪|Lukas,Jonas,Fritz,Marco,Max,Leon,Finn,Paul,Elias,Noah,Ben,Louis,Henry,Emil,Anton,David|Weber,Fischer,Braun,Wagner,Becker,Hoffmann,Schmidt,Schulz,Koch,Bauer,Richter,Klein,Wolf,Neumann,Schwarz,Zimmermann",
"French|🇫🇷|Hugo,Louis,Jules,Arthur,Mael,Raphael,Liam,Gabriel,Adam,Ethan,Noah,Leo,Paul,Antoine,Mehdi,Tony|Moreau,Dubois,Leroy,Roux,David,Bertrand,Morel,Fournier,Girard,Bonnet,Dupont,Lambert,Fontaine,Rousseau,Vincent,Muller",
"Italian|🇮🇹|Marco,Enzo,Luca,Matteo,Alessandro,Lorenzo,Francesco,Leonardo,Gabriele,Riccardo,Tommaso,Andrea,Simone,Davide,Federico,Stefano|Rossi,Greco,Conti,Russo,Ferrari,Greco,Marino,Moretti,Barbieri,Fontana,Santoro,Mariani,Rinaldi,Caruso,Ferrara,Galli",
"Spanish|🇪🇸|Rafael,Pablo,Hugo,Alejandro,Manuel,Javier,Carlos,Antonio,Jose,Francisco,David,Daniel,Sergio,Fernando,Jorge,Alberto|Mendez,Luna,Garcia,Rodriguez,Gonzalez,Fernandez,Lopez,Martinez,Sanchez,Perez,Gomez,Martin,Jimenez,Ruiz,Hernandez,Diaz",
"Brazilian|🇧🇷|Rafael,Thiago,Lucas,Gabriel,Pedro,Guilherme,Matheus,Joao,Vinicius,Felipe,Bruno,Rodrigo,Andre,Carlos,Eduardo,Leonardo|Silva,Santos,Oliveira,Souza,Pereira,Costa,Rodrigues,Almeida,Nascimento,Lima,Araujo,Fernandes,Carvalho,Gomes,Martins,Rocha",
"Argentine|🇦🇷|Lucas,Mateo,Santiago,Thiago,Benjamin,Juan,Marcos,Nicolas,Federico,Agustin,Facundo,Gonzalo,Rodrigo,Leandro,Brian,Ezequiel|Gonzalez,Rodriguez,Gomez,Fernandez,Lopez,Diaz,Martinez,Perez,Garcia,Sanchez,Romero,Sosa,Torres,Alvarez,Ruiz,Ramirez",
"Kazakh|🇰🇿|Gennadiy,Daniyar,Zhanibek,Serik,Alikhan,Nursultan,Temirlan,Bekzat,Olzhas,Marat,Azamat,Yerlan,Kanat,Dauren,Arman,Rustam|Golovkin,Yeleussinov,Alimkhanuly,Zhussupov,Seidakhmetov,Nurmagambetov,Tolegenov,Bekmukhambetov,Ospanov,Maratov,Azamatov,Yerlanov,Kanatov,Daurenov,Armanov,Rustamov",
"Uzbek|🇺🇿|Murodjon,Bektemir,Shakhram,Israil,Hasanboy,Odiljon,Sanjar,Timur,Jasur,Fazliddin,Abdumalik,Shavkat,Ulughbek,Bakhodir,Javlon,Doniyor|Akhmadaliev,Melikuziev,Giyasov,Madrimov,Dusmatov,Asadov,Tursunov,Rakhimov,Khalikov,Ergashev,Khalokov,Rakhmatov,Usmonov,Jalolov,Sharipov,Akbarov",
"Polish|🇵🇱|Krzysztof,Tomasz,Artur,Mateusz,Michal,Piotr,Adam,Lukasz,Dawid,Kamil,Bartosz,Rafal,Marcin,Pawel,Jakub,Szymon|Adamek,Nowak,Kowalski,Wisniewski,Wojcik,Kowalczyk,Lewandowski,Zielinska,Szymanski,Wozniak,Dabrowski,Kozlowski,Jankowski,Mazur,Krawczyk,Piotrowski",
"Irish|🇮🇪|Sean,Liam,Conor,Paddy,Michael,Cian,John,Patrick,Declan,Ciaran,Shane,Barry,Colm,Eamon,Fergal,Niall|Murphy,Byrne,Walsh,Kelly,O'Brien,Ryan,O'Connor,O'Neill,O'Reilly,Doyle,McCarthy,Gallagher,O'Doherty,Kennedy,Lynch,Murray",
"Canadian|🇨🇦|Lucas,Liam,Noah,Oliver,Ethan,Benjamin,William,James,Alexander,Henry,Leo,Jack,Logan,Owen,Caleb,Nathan|Smith,Brown,Tremblay,Martin,Roy,Gagnon,Lee,Bouchard,Gauthier,Morin,Lachance,Fortin,Ouellet,Pelletier,Belanger,Levesque",
"Australian|🇦🇺|Jack,Liam,Noah,Oliver,William,James,Leo,Henry,Charlie,Thomas,Alexander,George,Hudson,Lucas,Archie,Harrison|Smith,Jones,Williams,Brown,Wilson,Taylor,Johnson,White,Martin,Anderson,Thompson,Nguyen,Thomas,Walker,Harris,Lee",
"South Korean|🇰🇷|Min-Jun,Jae,Tae,Seo-Jun,Do-Yun,Ye-Jun,Si-Woo,Ha-Jun,Ji-Ho,Jun-Seo,Jun-Woo,Hyun-Woo,Do-Hyun,Ji-Min,Seo-Jin,Min-Ho|Kim,Park,Choi,Lee,Jung,Kang,Cho,Yoon,Shin,Han,Kwon,Hwang,Ahn,Song,Yang,Bae",
"Indonesian|🇮🇩|Rian,Daud,Ongen,Heri,Eko,Simon,Agus,Budi,Joko,Andi,Rizky,Fajar,Dimas,Bagus,Yoga,Arif|Jaya,Yudha,Purnama,Ambarita,Prabowo,Butarbutar,Saputra,Wijaya,Pratama,Nugroho,Hidayat,Kusuma,Putra,Anggraini,Setiawan,Hakim",
"Indian|🇮🇳|Vijender,Akash,Shiva,Amit,Manish,Gaurav,Sachin,Deepak,Rohit,Sandeep,Vikash,Satish,Naveen,Surender,Jaideep,Mandeep|Singh,Kumar,Sharma,Verma,Gupta,Mehta,Patel,Reddy,Nair,Iyer,Rao,Choudhary,Yadav,Mishra,Pandey,Tiwari",
"Pakistani|🇵🇰|Muhammad,Ali,Ahmed,Hassan,Usman,Bilal,Shahid,Imran,Kashif,Adnan,Waqas,Faisal,Naveed,Asif,Rizwan,Tariq|Khan,Ahmed,Ali,Hussain,Malik,Butt,Chaudhry,Sheikh,Iqbal,Raza,Shah,Siddiqui,Qureshi,Akhtar,Mahmood,Anwar",
"Turkish|🇹🇷|Avni,Selcuk,Murat,Emre,Burak,Serkan,Onur,Kerem,Deniz,Baris,Cem,Volkan,Hakan,Oguz,Erkan,Tolga|Yildirim,Aydin,Yilmaz,Kaya,Demir,Sahin,Celik,Arslan,Dogan,Kilic,Aslan,Cetin,Kara,Koc,Kurt,Ozkan",
"Egyptian|🇪🇬|Mohamed,Ahmed,Mahmoud,Mostafa,Karim,Omar,Youssef,Hassan,Ali,Ibrahim,Amr,Tarek,Sherif,Hossam,Adel,Wael|Ali,Mohamed,Hassan,Ibrahim,Ahmed,Mahmoud,Mostafa,Hussein,Abdelrahman,El-Sayed,Salem,Farouk,Osman,Hamdy,Shawky,Nasser",
"Ghanaian|🇬🇭|Kofi,Kwame,Isaac,Emmanuel,Richard,Azumah,Joshua,Samuel,Daniel,Michael,Joseph,David,Stephen,Prince,Alfred,Benjamin|Mensah,Clottey,Tagoe,Commey,Quartey,Nelson,Asamoah,Boateng,Osei,Appiah,Darko,Frimpong,Antwi,Gyasi,Addo,Owusu",
"South African|🇿🇦|Thabo,Sipho,Lunga,Bongani,Sibusiso,Mandla,Zolani,Phumlani,Siyabonga,Lwazi,Mthunzi,Nkosinathi,Thulani,Vuyani,Sandile,Lindokuhle|Mbeki,Ndlovu,Dlamini,Khumalo,Maseko,Ngcobo,Zulu,Mkhize,Shabalala,Nkosi,Mabaso,Hadebe,Sithole,Mthembu,Buthelezi,Zwane",
"Panamanian|🇵🇦|Roberto,Hilario,Eusebio,Ismael,Anselmo,Jorge,Luis,Carlos,Ernesto,Rafael,Victor,Miguel,Jose,Ricardo,Guillermo,Cesar|Duran,Zapata,Pedroza,Laguna,Moreno,Cordoba,Vasquez,Mendoza,Herrera,Castillo,Gonzalez,Rodriguez,Martinez,Perez,Sanchez,Caballero",
"Puerto Rican|🇵🇷|Felix,Wilfredo,Miguel,Juan,Ivan,Hector,Jose,Carlos,Daniel,Luis,Angel,Rafael,Orlando,Wilfred,Edwin,Alex|Trinidad,Gomez,Cotto,Lopez,Calderon,Camacho,Torres,Rivera,Ortiz,Santiago,Rosario,Vazquez,Cruz,Morales,Santos,DeLeon",
"Jamaican|🇯🇲|Nicholas,Glen,Donovan,Ricardo,Oshane,Kemar,Andre,Dwayne,Michael,Trevor,Sheldon,Courtney,Rohan,Barrington,Fabian,Leroy|Walters,Johnson,Ruddock,Clarke,Thomas,Brown,Williams,Campbell,Grant,Reid,Morgan,Bailey,Edwards,Robinson,Francis,Ellis",
"Angolan|🇦🇴|Jose,Manuel,Antonio,Carlos,Fernando,Miguel,Paulo,Domingos,Mateus,Andre,Pedro,Luis,Joaquim,Mario,Nelson,Adelino|dos Santos,Ferreira,Miguel,Antonio,Manuel,Jose,Fernandes,Gomes,Pereira,Rodrigues,Martins,Sousa,Carvalho,Teixeira,Moreira,Correia",
"Congolese|🇨🇩|Martin,Junior,Ilunga,Youri,Cedric,Arnold,Tresor,Dieumerci,Herve,Patrick,Christian,Joel,Emmanuel,Jonathan,Chadrack,Aristote|Bakole,Makabu,Kalenga,Kayembe,Mbuyi,Kabongo,Mukendi,Tshisekedi,Kabila,Mwamba,Mutombo,Nsimba,Kalonji,Mbala,Esende,Longo",
"Venezuelan|🇻🇪|Jorge,Lorenzo,Leo,Carlos,Edwin,Antonio,Rafael,Jose,Luis,Miguel,Jesus,Alexander,Freddy,Cesar,Manuel,Wilmer|Linares,Parra,Gamez,Canizales,Valero,Cermeno,Rojas,Hernandez,Gonzalez,Rodriguez,Perez,Martinez,Garcia,Lopez,Torres,Ramirez",
"Dominican|🇩🇴|Joan,Javier,Carlos,Luis,Hector,Jose,Rafael,Miguel,Juan,Pedro,Edwin,Francisco,Manuel,Angel,Victor,Argenis|Guzman,Fortuna,Adames,Sanchez,Garcia,Rodriguez,Perez,Martinez,Hernandez,Gonzalez,Lopez,Torres,Ramirez,Cruz,Reyes,Mendez",
"Colombian|🇨🇴|Miguel,Eleider,Oscar,Mauricio,Jose,Carlos,Luis,Jorge,Rafael,Daniel,Jhonny,Ender,Breidis,Yuberjen,Ceiber,Arley|Alvarez,Escandon,Negrete,Perez,Ramirez,Garcia,Rodriguez,Gonzalez,Martinez,Hernandez,Lopez,Torres,Valencia,Cardona,Restrepo,Mejia",
"Nicaraguan|🇳🇮|Roman,Alexis,Ricardo,Rosendo,Jose,Carlos,Luis,Miguel,Juan,Rafael,Felix,Eduardo,Byron,Moises,Cristofer,Keyvin|Gonzalez,Arguello,Mayorga,Alvarez,Lopez,Hernandez,Garcia,Martinez,Perez,Rodriguez,Sanchez,Ramirez,Torres,Flores,Vasquez,Reyes",
]

var NATIONS: Array = []
var FLAGS: Dictionary = {}
var NAME_POOL: Dictionary = {}

var rng = RandomNumberGenerator.new()
var boxers: Array = []
var week: int = 1
var year: int = 2027
var money: int = 250000
var gym_name: String = "Canvas Gym"
var save_name: String = "Career"
var news: Array = []
var next_id: int = 1
var champions: Dictionary = {} # div -> {body: boxer_id, "Regional": id, "Intercontinental": id}
var cards: Array = []
var tournaments: Array = []
var mandatories: Dictionary = {} # "div:body" -> boxer_id
var tournament_counter: int = 0
var oldest_champion: Dictionary = {"name": "", "age": 0, "div": ""}
var booked_bouts: Array = []
var custom_belts: Array = []
var custom_venues: Array = []
var promoters: Array = []
var offers: Array = []
var last_offer_msg: String = ""
var next_bout_id: int = 1
var next_record_uid: int = 1
var credibility: float = 50.0
var credibility_ledger: Array = []
var fighter_requests: Array = []
var promises: Array = []
var callouts: Array = []
var world_era: Dictionary = {}
var year_candidates: Dictionary = {}
var week_best_fight: Dictionary = {}
var next_request_id: int = 1 # v3.8: shared id for the two rows of one bout
var card_venue_override: Dictionary = {}
var settings: Dictionary = {"start_year": 2026, "bare_knuckle": false, "ref_sensitivity": "Standard", "outside_life": true, "ped_testing": "Standard", "start_level": "Regional", "roster": "Generated", "era": "2020-2026", "ratings": "CANVAS", "records_start": "Seeded", "mode": "Gym", "women": "Mixed cards", "fight_activity": "Normal"}
var ppv_counter: int = 0
var regional_champions: Dictionary = {} # "div|region" -> boxer_id (circuit title)
var gym_level: int = 1
var staff: Dictionary = {"cutman": 1, "physio": 0, "nutritionist": 0, "head_coach": 1, "scout": 0}
var broadcast: Dictionary = {"deal": "Local TV", "weekly": 0, "until_year": 0}
var ticket_price: int = 50
var hof_inducted: Array = []
var fighter_library: Array = []
var saved_fightplans: Array = [] # v3.9 player-saved corner plans
var _id_index: Dictionary = {}
var _name_index: Dictionary = {}
var _div_index: Dictionary = {}
var _index_dirty: bool = true
var _rank_cache: Dictionary = {}
var _rank_cache_week: int = -1
var _ovr_cache: Dictionary = {}
var _score_cache: Dictionary = {}
var _rank_of_cache: Dictionary = {}

func _rebuild_index() -> void:
	_id_index.clear(); _div_index.clear(); _name_index.clear()
	for d in DIVISIONS.size(): _div_index[d] = []
	for b in boxers:
		_id_index[int(b.id)] = b
		if not _name_index.has(String(b.name)): _name_index[String(b.name)] = b
		if int(b.div) >= 0 and int(b.div) < DIVISIONS.size():
			_div_index[int(b.div)].append(b)
	_index_dirty = false

func _ensure_index() -> void:
	if _index_dirty or _id_index.size() != boxers.size():
		_rebuild_index()
const REFEREES := ["Mills Lane Jr", "Kenny Baylor", "Tony Weekes", "Harvey Dodd", "Steve Smalley", "Jack Reese", "Victor Lough", "Howard Frost", "Giuseppe Quarta", "Pawel Karda"]
const REF_LEVELS := ["Lenient", "Standard", "Strict"]
const PROMOTER_DEFS := [
	["Silas Crowe", "The Showman", 95000000, 35], ["Viktor Dragan", "The Shark", 140000000, 72],
	["Eddie Marlowe", "Old School", 60000000, 12], ["Rashid Al-Farsi", "The Prince", 300000000, 45],
	["Frankie Doyle", "The Fixer", 45000000, 88], ["Kenji Mori", "The Honourable", 80000000, 5],
	["Lola Vasquez", "La Reina", 70000000, 28], ["Dmitri Volkov", "The Oligarch", 220000000, 64]]

func _init(seed_val: int = 0) -> void:
	if seed_val != 0:
		rng.seed = seed_val
	else:
		rng.randomize()
	for row in NATION_DATA:
		var parts = String(row).split("|")
		NATIONS.append(parts[0])
		FLAGS[parts[0]] = parts[1]
		NAME_POOL[parts[0]] = {"first": parts[2].split(","), "last": parts[3].split(",")}

func default_settings() -> Dictionary:
	return {"start_year": 2026, "bare_knuckle": false, "ref_sensitivity": "Standard", "outside_life": true, "ped_testing": "Standard", "start_level": "Regional", "roster": "Generated", "era": "2020-2026", "ratings": "CANVAS", "records_start": "Seeded", "mode": "Gym", "women": "Mixed cards", "fight_activity": "Normal"}

func apply_settings(cfg: Dictionary) -> void:
	settings = default_settings()
	for k in cfg.keys(): settings[k] = cfg[k]
	settings["start_year"] = clampi(int(settings.get("start_year", 2026)), 1950, 2026)
	if not REF_LEVELS.has(String(settings.get("ref_sensitivity", "Standard"))): settings["ref_sensitivity"] = "Standard"
	if not ["Relaxed", "Standard", "Strict"].has(String(settings.get("ped_testing", "Standard"))): settings["ped_testing"] = "Standard"
	if not CIRCUITS.has(String(settings.get("start_level", "Regional"))): settings["start_level"] = "Regional"
	if not ["Generated", "Real", "Mixed", "Real + Journeymen"].has(String(settings.get("roster", "Generated"))): settings["roster"] = "Generated"
	if not ERAS.has(String(settings.get("era", "2020-2026"))): settings["era"] = "2020-2026"
	if not ["CANVAS", "BoxRec"].has(String(settings.get("ratings", "CANVAS"))): settings["ratings"] = "CANVAS"
	if not ["Seeded", "0-0"].has(String(settings.get("records_start", "Seeded"))): settings["records_start"] = "Seeded"
	if not ["Gym", "Sandbox"].has(String(settings.get("mode", "Gym"))): settings["mode"] = "Gym"
	if not ["Off", "Separate world", "Mixed cards"].has(String(settings.get("women", "Mixed cards"))): settings["women"] = "Mixed cards"
	if not ACTIVITY_LEVELS.has(String(settings.get("fight_activity", "Normal"))): settings["fight_activity"] = "Normal"

func is_bare_knuckle() -> bool:
	return bool(settings.get("bare_knuckle", false))


## --- v1.9 real world / BoxRec ratings --------------------------------
func roster_mode() -> String:
	return String(settings.get("roster", "Generated"))

func is_real_mode() -> bool:
	return roster_mode() == "Real"

## v3.6 fourth roster: every real boxer of the era, plus a deep pool of
## generated club journeymen underneath them to learn on. The real men
## climb over the journeymen; the journeymen never take over the titles.
func is_real_journeymen_mode() -> bool:
	return roster_mode() == "Real + Journeymen"

func is_generated_journeyman(b: Dictionary) -> bool:
	return bool(b.get("generated_journeyman", false))

func is_real_world() -> bool:
	return roster_mode() != "Generated"

func boxrec_ratings() -> bool:
	return String(settings.get("ratings", "CANVAS")) == "BoxRec"

func is_sandbox() -> bool:
	return String(settings.get("mode", "Gym")) == "Sandbox"

func zero_records_start() -> bool:
	return String(settings.get("records_start", "Seeded")) == "0-0"

## --- v3.7 fight activity ---------------------------------------------------
## How often the sport fights, chosen by the player. It is a probability
## dial, not a fixture list: it scales rest between fights, card size,
## booking volume, offer rate and each man's chance of wanting a date.
## Injuries, drug bans, medical/outside-life unavailability and booked
## bouts are NEVER scaled. Each fighter still chooses his own layoff:
## age, commitment, personality, money, appeal, damage and style bend
## his personal target around the setting. Champions fight less than
## prospects at every level. Normal is the old pace.
const ACTIVITY_LEVELS := ["Rare", "Low", "Normal", "Busy", "Very Busy"]
const ACTIVITY_MULT := {"Rare": 0.35, "Low": 0.65, "Normal": 1.0, "Busy": 1.6, "Very Busy": 2.4}

func fight_activity() -> String:
	return String(settings.get("fight_activity", "Normal"))

func activity_mult() -> float:
	return float(ACTIVITY_MULT.get(fight_activity(), 1.0))

# Measured over a simulated year (v3.7 bench): champions and the average
# active fighter. Prospects and journeymen are targeted busier than
# champions at every level; the huge pool keeps averages modest.
static func activity_pace_text_static(level: String) -> String:
	match level:
		"Rare": return "Champions ~1 fight/yr, typical fighter ~0.6/yr. Big fights are events."
		"Low": return "Champions ~1.4 fights/yr, typical fighter ~0.8/yr."
		"Busy": return "Champions ~2.2 fights/yr, typical fighter ~2/yr."
		"Very Busy": return "Champions ~3 fights/yr, typical fighter ~2.9/yr. Old-school grind."
		_: return "Champions ~1.6 fights/yr, typical fighter ~1.3/yr, prospects busier."

func activity_pace_text(level: String = "") -> String:
	return activity_pace_text_static(level if level != "" else fight_activity()) + " Injuries and bans still take as long as they take."

func _activity_base_target(b: Dictionary) -> float:
	if is_champion(b): return 2.5
	if rank_of(b) <= 15: return 3.5
	if is_journeyman(b) or is_generated_journeyman(b): return 6.5
	if int(b.age) <= 24 or total_fights(b) < 10: return 6.0
	return 4.5

## Personal target fights/year: the setting, bent by the man himself.
func target_fights_per_year(b: Dictionary, include_setting: bool = true) -> float:
	var t = _activity_base_target(b)
	var age = int(b.age)
	if age <= 23: t *= 1.15
	elif age >= 38: t *= 0.45
	elif age >= 34: t *= 0.65
	elif age >= 30: t *= 0.85
	t *= 0.82 + float(b.get("commitment", 60)) / 300.0 # hungry, committed men stay busy
	var pers: Dictionary = b.get("personality", {})
	t *= 0.92 + float(pers.get("discipline", 50)) / 625.0 + float(pers.get("confidence", 50)) / 1250.0
	t *= 0.95 + float(b.attrs.get("aggression", 50)) / 1000.0
	var earn = int(b.get("earnings", 0))
	if earn > 5000000: t *= 0.75 # rich men pick their spots
	elif earn > 1000000: t *= 0.88
	elif earn < 50000: t *= 1.12 # poor men need the purse
	if int(b.get("appeal", 50)) > 75: t *= 0.85 # stars are events, not undercard filler
	if float(b.get("damage", 0.0)) > 40.0: t *= 0.80 # a career of wars slows a man down
	match style_of(b):
		"Swarmer", "Volume Puncher": t *= 1.10
		"Slick Boxer", "Counterpuncher": t *= 0.90
		"Slugger": t *= 0.95
	if include_setting: t *= activity_mult()
	return clampf(t, 0.3, 16.0)

## Does he want a date this week? Probability rises the longer he has
## sat out against his personal interval; long overdue always says yes.
## The roll is fixed for the week so repeated pool checks agree.
func activity_wants_fight(b: Dictionary) -> bool:
	if b.mine or b.retired: return true
	var last = int(b.get("last_fight_abs", -99))
	if last < 0: return true
	var since = abs_week() - last
	var interval = 52.0 / target_fights_per_year(b)
	if float(since) >= interval * 1.6: return true
	var ratio = float(since) / interval
	var p = clampf(ratio * ratio * 0.55, 0.02, 0.92)
	var roll = float(absi(hash(str(int(b.id)) + ":" + str(abs_week()))) % 1000) / 1000.0
	return roll < p

func activity_year_cap() -> int:
	match fight_activity():
		"Rare": return 2
		"Low": return 3
		"Busy": return 8
		"Very Busy": return 11
		_: return 5

func activity_card_bouts() -> int:
	match fight_activity():
		"Rare": return 4
		"Low": return 7
		"Busy": return 13
		"Very Busy": return 16
		_: return 10

func activity_offcard_bouts() -> float:
	match fight_activity():
		"Rare": return 0.5
		"Low": return 1.0
		"Busy": return 3.0
		"Very Busy": return 4.0
		_: return 2.0

func activity_booked_target() -> int:
	match fight_activity():
		"Rare": return 22
		"Low": return 40
		"Busy": return 88
		"Very Busy": return 120
		_: return 60

func activity_booking_lead() -> int:
	match fight_activity():
		"Rare": return rng.randi_range(6, 14)
		"Low": return rng.randi_range(4, 11)
		"Busy": return rng.randi_range(2, 6)
		"Very Busy": return rng.randi_range(1, 4)
		_: return rng.randi_range(3, 9)

## Rest after a fight, scaled by the setting and the man's own appetite.
## Only rest: injury/ban/unavailable weeks are set elsewhere, untouched.
func activity_rest_weeks(b: Dictionary, base: int) -> int:
	var personal = target_fights_per_year(b, false) / _activity_base_target(b)
	var weeks = float(base) / sqrt(activity_mult()) / clampf(personal, 0.7, 1.4)
	return clampi(int(round(weeks)), 3, 52)

## Major sanctioning bodies active this year. Real careers run history:
## WBA/WBC only before 1983, IBF joins 1983, WBO joins 1988.
func bodies() -> Array:
	if not is_real_world(): return BODIES.duplicate()
	if year < 1983: return ["WCB", "GBA"]
	if year < 1988: return ["WCB", "GBA", "IBX"]
	return BODIES.duplicate()

func is_world_belt(belt: String) -> bool:
	return bodies().has(belt) or (belt == "RING" and is_real_world())

func belt_label(belt: String, holder: Dictionary = {}) -> String:
	if not is_real_world(): return belt
	if belt == "Regional":
		var region = String(holder.get("region", "")) if not holder.is_empty() else ""
		return String(REGION_TITLES.get(region, "Regional"))
	return String(REAL_BODY_LABEL.get(belt, belt))

func belt_labels(belts: Array, holder: Dictionary = {}) -> String:
	var out: Array = []
	for belt in belts: out.append(belt_label(String(belt), holder))
	return ", ".join(out)

func body_full_name(belt: String) -> String:
	if is_real_world(): return String(REAL_BODY_NAMES.get(belt, belt_label(belt)))
	return String(BODY_NAMES.get(belt, belt))

func is_free_agent(b: Dictionary) -> bool:
	return not bool(b.get("mine", false)) and int(b.get("promoter_id", -1)) == -1 and not bool(b.get("retired", false))

## --- v2.1 record-based ratings (BOTH systems) ---------------------------
## Name value and attributes do not rate a man: his record does, and
## specifically WHO he beat. A 0-0 Duran is unrated (an elite amateur
## pedigree earns one star at most). Journeymen are unrated: no stars,
## no BoxRec points shown, below every rated man in BoxRec rankings.
## Stars then run 1 (rare) to 5 (elite, established against quality).

## Quality of an opponent from his record alone, 0..~1.4.
func opp_record_quality(w: int, l: int, d: int) -> float:
	var fights = w + l + d
	if fights <= 0: return 0.0
	var net = float(w) - float(l) * 0.85
	var volume = clampf(float(fights) / 14.0, 0.2, 1.0)
	return clampf(net / 24.0, 0.0, 1.1) * volume

## Record score: quality wins pay, losses to quality men are cheap,
## losses to journeymen are expensive. No record, no score.
func record_score(b: Dictionary) -> float:
	var fights = int(b.wins) + int(b.losses) + int(b.draws)
	if fights <= 0: return 0.0
	# Cached: sort comparators ask for stars constantly.
	var ckey = "%d-%d-%d-%d" % [int(b.wins), int(b.losses), int(b.draws), b.history.size()]
	var cid = int(b.get("id", -1))
	if cid >= 0 and _score_cache.has(cid) and String(_score_cache[cid][0]) == ckey:
		return float(_score_cache[cid][1])
	var win_vals: Array = []
	var loss_vals: Array = []
	var seen_w = 0
	var seen_l = 0
	for h in b.history:
		var q = opp_record_quality(int(h.get("opp_w", 0)), int(h.get("opp_l", 0)), int(h.get("opp_d", 0)))
		var res = String(h.get("result", ""))
		if res == "W":
			seen_w += 1
			var v = 14.0 + 95.0 * q
			if String(h.get("method", "")) in ["KO", "TKO", "RTD"]: v += 5.0
			if bool(h.get("title", false)): v += 25.0
			win_vals.append(v)
		elif res == "L":
			seen_l += 1
			loss_vals.append(maxf(3.0, 30.0 - 34.0 * q))
		elif res == "D":
			win_vals.append(6.0 + 45.0 * q)
	var miss_w = maxi(0, int(b.wins) - seen_w)
	var miss_l = maxi(0, int(b.losses) - seen_l)
	if miss_w + miss_l > 0:
		var implied_q = opp_record_quality(int(b.wins), int(b.losses), int(b.draws))
		for i in miss_w: win_vals.append(10.0 + 70.0 * implied_q)
		for i in miss_l: loss_vals.append(maxf(3.0, 24.0 - 26.0 * implied_q))
	# Diminishing returns: the best wins define a man, the 60th win over
	# a nobody adds almost nothing. Same for losses.
	win_vals.sort_custom(func(x, y): return x > y)
	loss_vals.sort_custom(func(x, y): return x > y)
	var score = 0.0
	for i in win_vals.size(): score += float(win_vals[i]) / (1.0 + float(i) * 0.20)
	for i in loss_vals.size(): score -= float(loss_vals[i]) / (1.0 + float(i) * 0.25)
	# Established and undefeated is worth real money in the ratings.
	if int(b.losses) == 0 and int(b.wins) >= 10:
		score += float(int(b.wins) - 9) * 7.0
	score = maxf(0.0, score)
	if cid >= 0: _score_cache[cid] = [ckey, score]
	return score

func boxer_stars(b: Dictionary) -> int:
	var fights = int(b.wins) + int(b.losses) + int(b.draws)
	if fights <= 0:
		# Just left the amateurs: pedigree alone, one star at most.
		return 1 if int(b.get("pedigree", 0)) >= 84 and int(b.get("am_wins", 0)) >= 80 else 0
	var score = record_score(b)
	var stars = 0
	if score >= 1150.0: stars = 5
	elif score >= 900.0: stars = 4
	elif score >= 600.0: stars = 3
	elif score >= 450.0: stars = 2
	elif score >= 300.0: stars = 1
	# Established gates: stars must be earned over a real record.
	if stars >= 3 and int(b.wins) < 10: stars = 2
	if stars >= 4 and int(b.wins) < 15: stars = 3
	if stars >= 5 and int(b.wins) < 18 and not is_champion(b): stars = 4
	if stars == 4 and is_champion(b) and score >= 1000.0: stars = 5
	# A losing record is a journeyman record, however busy he has been.
	if int(b.losses) > int(b.wins): stars = 0
	return stars

func is_rated(b: Dictionary) -> bool:
	# A huge upset win banks real points before the record alone rates him.
	return boxer_stars(b) > 0 or float(b.get("boxrec_points", 0.0)) >= 300.0

## BoxRec points are record score. Unrated men hold no points.
func seed_boxrec(b: Dictionary) -> float:
	if int(b.wins) + int(b.losses) + int(b.draws) <= 0:
		return 25.0 if boxer_stars(b) > 0 else 0.0
	if not is_rated(b): return 0.0
	return clampf(record_score(b), 0.0, 2600.0)

func boxrec_points(b: Dictionary) -> float:
	if not b.has("boxrec_points"): b["boxrec_points"] = seed_boxrec(b)
	if not is_rated(b) and float(b.boxrec_points) < 120.0: return 0.0
	return float(b.boxrec_points)

## CANVAS sanctioning points run on the same record evidence, smaller scale.
func seed_canvas_points(b: Dictionary) -> float:
	if int(b.wins) + int(b.losses) + int(b.draws) <= 0:
		return maxf(0.0, float(overall(b)) - 40.0) * 0.5 + float(b.get("pedigree", 0)) * 0.05 # 0-0 rankings run on rating (BoxRec points stay 0/unrated)
	return record_score(b) / 8.0

## Upcoming-fight stars (preview): both records must be established.
## Five stars needs two elite rated men; an undefeated established man
## against a champion is the classic five-star fight. A 0-0 name, however
## famous, drags the bout to his own level.
func bout_stars(a: Dictionary, b: Dictionary) -> int:
	var sa = boxer_stars(a)
	var sb = boxer_stars(b)
	var lo = mini(sa, sb)
	var hi = maxi(sa, sb)
	if lo <= 0: return 0
	var stars = lo
	if hi >= lo + 2: stars = lo + 1
	var undef_est = (int(a.losses) == 0 and int(a.wins) >= 15) or (int(b.losses) == 0 and int(b.wins) >= 15)
	if sa >= 4 and sb >= 4 and (undef_est or (is_champion(a) and is_champion(b))):
		stars = 5
	elif sa >= 4 and sb >= 4:
		stars = maxi(stars, 4)
	return clampi(stars, 0, 5)

## Post-fight stars: the preview re-rated by what actually happened.
## A blowout was never as fair as billed and drops; a war between
## established men rises. Stored on the record row.
func bout_stars_final(a: Dictionary, b: Dictionary, f: Dictionary) -> int:
	var preview = bout_stars(a, b)
	if preview <= 0: return 0
	var method = String(f.get("method", ""))
	var rnd = int(f.get("round", 0))
	var total = maxi(1, int(f.get("rounds_total", 12)))
	var kd = int(f.get("kd_a", 0)) + int(f.get("kd_b", 0))
	var totals = judge_totals(f) if f.has("deductions_a") else []
	var margin = 99
	if not totals.is_empty():
		margin = 0
		for t in totals: margin = maxi(margin, absi(int(t[0]) - int(t[1])))
	var blowout = (method in ["KO", "TKO", "RTD"] and rnd <= 2) or (method in ["Unanimous Decision", "Decision", "Points"] and margin >= 9)
	var war = kd >= 3 or (method in ["Split Decision", "Majority Decision", "Split Draw", "Majority Draw", "Unanimous Draw"]) or (method in ["KO", "TKO", "RTD"] and rnd >= total - 2 and kd >= 1) or (margin <= 2 and rnd >= total)
	if blowout: return maxi(1, preview - 1)
	if war: return mini(5, preview + 1) if mini(boxer_stars(a), boxer_stars(b)) >= 3 else preview
	return preview

func stars_text(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(maxi(0, 5 - n)) if n > 0 else "unrated"

func div_name(div: int) -> String:
	return ("BK " + DIVISIONS[div]) if is_bare_knuckle() else DIVISIONS[div]

func region_of(nation: String) -> String:
	return String(NATION_REGION.get(nation, EXTRA_REGION.get(nation, "Western Europe")))

func circuit_of(b: Dictionary) -> int:
	return clampi(int(b.get("circuit", 3)), 0, 3)

func circuit_label(b: Dictionary) -> String:
	return CIRCUITS[circuit_of(b)]

func div_for_weight(kg: float) -> int:
	for d in DIVISIONS.size() - 1:
		if kg <= float(DIV_LIMITS[d]) + 0.05: return d
	return DIVISIONS.size() - 1

## May a fighter at his circuit level take this opponent? Regional men
## fight around home; each promotion widens the map. World = anywhere.
## Elite amateurs and champions are exempt (fast track / title business).
func circuit_allows(a: Dictionary, b: Dictionary) -> bool:
	var lvl = circuit_of(a)
	if lvl >= 3 or is_champion(a) or is_champion(b): return true
	if is_elite_amateur(a) and total_fights(a) <= 6: return true
	var ra = String(a.get("region", region_of(String(a.nation))))
	var rb = String(b.get("region", region_of(String(b.nation))))
	if ra == rb: return true
	var near: Array = REGION_NEIGHBOURS.get(ra, [])
	# Pure Real has no generated local fill by design. A Regional man may
	# travel to a neighbouring real scene rather than stall for lack of
	# local opponents in his division.
	if lvl == 0: return is_real_mode() and near.has(rb)
	if near.has(rb): return true
	if lvl == 1: return false
	# Continental: anywhere on the same broad landmass group.
	for n in near:
		if (REGION_NEIGHBOURS.get(n, []) as Array).has(rb): return true
	return false

func regional_rankings(div: int, region: String) -> Array:
	_ensure_index()
	var out: Array = []
	for b in _div_index.get(div, []):
		if int(b.div) == div and not b.retired and String(b.get("region", "")) == region:
			out.append(b)
	out.sort_custom(func(x, y): return ranking_score(x) > ranking_score(y))
	return out

func regional_champion(div: int, region: String) -> Dictionary:
	var id = int(regional_champions.get("%d|%s" % [div, region], -1))
	var holder = by_id(id)
	if not holder.is_empty() and not holder.retired and int(holder.div) == div:
		return holder
	var ranked = regional_rankings(div, region)
	return ranked[0] if not ranked.is_empty() else {}

func _crown_regional_champions() -> void:
	regional_champions.clear()
	for d in DIVISIONS.size():
		for region in REGIONS:
			# v3.1h: circuit crown goes to the best man below world level.
			for cand in regional_rankings(d, region):
				if String(cand.get("gender", "M")) == "M" and not cand.retired and not is_champion(cand) and circuit_of(cand) < 3:
					regional_champions["%d|%s" % [d, region]] = int(cand.id)
					break

func pick_regional_venue(region: String) -> Dictionary:
	var pool: Array = REGION_VENUES.get(region, [])
	if pool.is_empty(): return pick_venue(1)
	var v: Array = pool[rng.randi() % pool.size()]
	return {"name": String(v[0]), "city": "", "nation": String(v[1]), "stars": rng.randi_range(1, 2), "capacity": rng.randi_range(800, 6000), "custom": false}

func ref_factor(level: String = "") -> float:
	var l = level if level != "" else String(settings.get("ref_sensitivity", "Standard"))
	match l:
		"Lenient": return 0.55
		"Strict": return 1.75
		_: return 1.0

func assign_referee() -> Dictionary:
	# Career setting is the house style; the named referee drifts it.
	var base = REF_LEVELS.find(String(settings.get("ref_sensitivity", "Standard")))
	if is_real_world():
		var pool: Array = []
		for r in REAL_REFEREES:
			if year >= int(r[1]) and year <= int(r[2]): pool.append(r)
		if not pool.is_empty():
			var pick: Array = pool[rng.randi() % pool.size()]
			var idx2 = clampi(base + int(pick[3]) + (rng.randi_range(-1, 1) if rng.randf() < 0.2 else 0), 0, 2)
			return {"name": String(pick[0]), "sensitivity": REF_LEVELS[idx2]}
	var idx = clampi(base + (rng.randi_range(-1, 1) if rng.randf() < 0.35 else 0), 0, 2)
	return {"name": REFEREES[rng.randi() % REFEREES.size()], "sensitivity": REF_LEVELS[idx]}

func amateur_label(b: Dictionary) -> String:
	var medal = String(b.get("am_medal", ""))
	var m = (" • " + medal + " medallist") if medal != "" else ""
	return "Amateur %d-%d%s" % [int(b.get("am_wins", 0)), int(b.get("am_losses", 0)), m]

func is_elite_amateur(b: Dictionary) -> bool:
	return int(b.get("pedigree", 0)) >= 80

func era_label() -> String:
	if year < 1970: return "the old-school era of smoke-filled halls"
	if year < 1990: return "the fifteen-round hangover era"
	if year < 2010: return "the pay-per-view boom"
	return "the modern streaming era"

func flag_of(nation: String) -> String:
	return String(FLAGS.get(nation, EXTRA_FLAGS.get(nation, "🏳️")))

func random_name(nation: String) -> String:
	var pool: Dictionary = NAME_POOL.get(nation, NAME_POOL["British"])
	var firsts: Array = pool.first
	var lasts: Array = pool.last
	return String(firsts[rng.randi() % firsts.size()]) + " " + String(lasts[rng.randi() % lasts.size()])

func random_first(nation: String) -> String:
	var pool: Dictionary = NAME_POOL.get(nation, NAME_POOL["British"])
	var firsts: Array = pool.first
	return String(firsts[rng.randi() % firsts.size()])

func random_surname(nation: String) -> String:
	var pool: Dictionary = NAME_POOL.get(nation, NAME_POOL["British"])
	var lasts: Array = pool.last
	return String(lasts[rng.randi() % lasts.size()])

func first_of(full_name: String) -> String:
	return full_name.split(" ")[0]

func surname_of(full_name: String) -> String:
	var i = full_name.find(" ")
	return full_name.substr(i + 1) if i >= 0 else full_name

## True when both name parts come from that nation's pool.
func name_matches_nation(full_name: String, nation: String) -> bool:
	if not NAME_POOL.has(nation): return false
	var pool: Dictionary = NAME_POOL[nation]
	return (pool.first.has(first_of(full_name)) or FEMALE_FIRST.has(first_of(full_name))) and pool.last.has(surname_of(full_name))

## Make `c` the brother of `a`: same nation, same surname, and a first
## name drawn from that nation's pool (never c's old first name, which
## belonged to whatever nation c was generated with).
func _make_brother(a: Dictionary, c: Dictionary) -> void:
	c.nation = a.nation
	c["region"] = region_of(String(a.nation))
	var first = random_first(String(a.nation))
	var guard = 0
	while first == first_of(String(a.name)) and guard < 8:
		first = random_first(String(a.nation))
		guard += 1
	c.name = first + " " + surname_of(String(a.name))
	c.brother_id = a.id
	a.brother_id = c.id
	set_opinion(a, c.id, 2)
	set_opinion(c, a.id, 2)

func _invalidate_caches() -> void:
	_rank_cache.clear()
	_ovr_cache.clear()
	_rank_of_cache.clear()

func overall(b: Dictionary) -> int:
	var cid = int(b.get("id", -1))
	if cid >= 0 and _ovr_cache.has(cid): return int(_ovr_cache[cid])
	var a: Dictionary = b.attrs
	var v = float(a.power)*0.16 + float(a.speed)*0.14 + float(a.chin)*0.11 + float(a.stamina)*0.12 \
		+ float(a.defence)*0.14 + float(a.ring_iq)*0.12 + float(a.jab)*0.08 + float(a.footwork)*0.07 + float(a.toughness)*0.06
	var ovr = int(round(v))
	if cid >= 0: _ovr_cache[cid] = ovr
	return ovr

func style_of(b: Dictionary) -> String:
	var a: Dictionary = b.attrs
	# Decision merchants first: low power, elite skill/defence/volume.
	# They win rounds, not shootouts, and the engine treats them so.
	if a.power <= 58 and a.defence >= 74 and a.jab >= 72 and a.footwork >= 70: return "Slick Boxer"
	if a.power <= 64 and a.aggression >= 74 and a.stamina >= 74 and int(a.get("hand_speed", a.speed)) >= 72: return "Volume Puncher"
	if a.aggression >= 72 and a.stamina >= 65: return "Swarmer"
	if a.power >= 75 and a.defence < 62: return "Slugger"
	if a.footwork >= 70 and a.jab >= 68: return "Outboxer"
	if a.defence >= 72 and a.ring_iq >= 70: return "Counterpuncher"
	return "Boxer-Puncher"

func diet_info(diet: String) -> Dictionary:
	match diet:
		"Bulk Up": return {"cost": 900, "weight": 0.22, "fitness": 1, "stamina": 0, "morale": 1, "desc": "Gain size and strength, risk outgrowing the division."}
		"Lean Cut": return {"cost": 700, "weight": -0.18, "fitness": 2, "stamina": 1, "morale": -1, "desc": "Shed weight, sharper engine, hungrier fighter."}
		"Premium Camp": return {"cost": 2400, "weight": 0.0, "fitness": 4, "stamina": 1, "morale": 2, "desc": "Chef, nutritionist, recovery. Expensive, effective."}
		"Cheap & Cheerful": return {"cost": 150, "weight": 0.10, "fitness": -2, "stamina": 0, "morale": 1, "desc": "Saves money. Waistline and fitness suffer."}
		"Strict Weight Cut": return {"cost": 1100, "weight": -0.35, "fitness": -3, "stamina": -1, "morale": -3, "desc": "Brutal cut to make a lower division. Drains him."}
		_: return {"cost": 500, "weight": 0.0, "fitness": 1, "stamina": 0, "morale": 0, "desc": "Sensible food, steady weight."}

func div_weight_range(div: int) -> Array:
	var lo = 42.0 if div == 0 else float(DIV_LIMITS[div - 1])
	var hi = 125.0 if div == DIVISIONS.size() - 1 else float(DIV_LIMITS[div])
	return [lo, hi]

func make_boxer(div: int, tier: float, age: int, nation_override: String = "") -> Dictionary:
	var base = 38.0 + tier * 48.0
	var attrs = {}
	for k in ATTRS:
		attrs[k] = clampi(int(round(base + rng.randf_range(-13.0, 13.0))), 15, 97)
	attrs["aggression"] = clampi(int(round(rng.randf_range(30.0, 92.0))), 15, 97)
	for k in EXT_ATTRS:
		attrs[k] = clampi(int(round(base + rng.randf_range(-14.0, 14.0))), 15, 99)
	attrs["strength"] = clampi(int(round(float(attrs["power"]) * 0.8 + rng.randf_range(-6.0, 10.0))), 15, 99)
	attrs["hand_speed"] = clampi(int(round(float(attrs["speed"]) * 0.85 + rng.randf_range(-5.0, 10.0))), 15, 99)
	attrs["guarding"] = clampi(int(round(float(attrs["defence"]) * 0.9 + rng.randf_range(-8.0, 8.0))), 15, 99)
	attrs["cunning"] = clampi(int(round(float(attrs["ring_iq"]) * 0.9 + rng.randf_range(-8.0, 10.0))), 15, 99)
	var nation = nation_override if nation_override != "" else String(NATIONS[rng.randi() % NATIONS.size()])
	var personality = {}
	for k in PERSONALITY:
		personality[k] = clampi(int(round(rng.randfn(50.0, 18.0))), 5, 98)
	personality["aggression"] = int(attrs["aggression"])
	var wr = div_weight_range(div)
	var weight = rng.randf_range(float(wr[0]) + 0.4, float(wr[1]) - 0.4)
	if div == DIVISIONS.size() - 1: weight = rng.randf_range(102.0, 125.0)
	var b = {
		"id": next_id, "name": random_name(nation),
		"nick": NICKS[rng.randi() % NICKS.size()] if rng.randf() < 0.4 else "",
		"nation": nation, "div": div, "age": age, "weight_kg": weight,
		"stance": "Southpaw" if rng.randf() < 0.22 else "Orthodox",
		"attrs": attrs, "personality": personality,
		"wins": 0, "losses": 0, "draws": 0, "kos": 0, "ncs": 0,
		"points": 0.0, "morale": rng.randi_range(45, 80), "fitness": rng.randi_range(70, 100),
		"potential": clampi(int(round(base + rng.randf_range(2.0, 20.0))), 40, 99),
		"peak_age": rng.randi_range(26, 33), "injured_weeks": 0, "rest_weeks": 0,
		"mine": false, "retired": false, "training": "Balanced", "diet": DIETS[rng.randi() % 3],
		"earnings": 0, "contract_weeks": 0, "appeal": rng.randi_range(20, 90),
		"history": [], "opinions": {}, "brother_id": -1,
		"ped_using": false, "ped_weeks": 0, "banned_weeks": 0, "tests_passed": 0,
		"dominant_hand": "Left" if rng.randf() < 0.82 else "Right",
		"height_cm": 0.0, "reach_cm": 0.0, "commitment": rng.randi_range(35, 100),
		"belts": [], "regional_belts": [], "title_history": {}, "accolades": [],
		"earnings_year": 0, "earnings_prev": 0, "attr_delta": {}, "body_points": {},
		"year_wins": 0, "year_kos": 0, "year_title_wins": 0, "awards": 0,
		"undisputed_divs": [], "tournament_wins": 0, "legacy_bonus": 0.0,
		"booked_bout": -1, "booked_opp": -1, "booked_abs": 0, "fights_year": 0,
		"last_fight_abs": -99, "promoter_id": -1, "custom_belts": [], "former_champion": false,
		"am_wins": 0, "am_losses": 0, "am_medal": "", "am_titles": 0, "pedigree": 0,
		"damage": 0.0, "training_injuries": 0, "unavailable_weeks": 0, "life_events": 0,
		"farewell": false, "forced_retirement": "", "investigated": false, "generated_journeyman": false,
		"retired_abs": -1, "retirements": 0, "comebacks": 0, "comeback_rust": 0, "comeback_pending": false, "hof_eligible_abs": -1, "comeback_whisper_abs": -999,
		"region": region_of(nation), "circuit": 0, "circuit_wins": 0, "boxrec_points": 0.0, "free_agent_since": -1,
		"pro_since_abs": -1, "debut_year": 0, "residence": "", "birthplace": "", "gender": "M", "camp": "Home gym", "sparring": "Club level", "cutman": 50, "hype": 0, "div_move_abs": -999, "exhibition": false, "natural_div": div, "natural_kg": weight, "div_moves": 0,
	}
	b["birthplace"] = city_for(nation)
	b["residence"] = b["birthplace"] if rng.randf() < 0.55 else city_for(nation)
	var base_h = 155.0 + float(div) * 2.2
	b["height_cm"] = base_h + rng.randf_range(-6.0, 9.0)
	b["reach_cm"] = float(b["height_cm"]) + rng.randf_range(-4.0, 11.0)
	# Amateur pedigree: most men had a modest unpaid career; a rare few
	# arrive Lomachenko-style, hundreds of wins and a medal, and get fast-tracked.
	var elite_chance = 0.015 + maxf(0.0, tier - 0.75) * 0.22
	if rng.randf() < elite_chance:
		b.am_wins = rng.randi_range(150, 396)
		b.am_losses = rng.randi_range(1, 15)
		b.am_medal = ["Gold", "Gold", "Silver", "Bronze"][rng.randi() % 4]
		b.am_titles = rng.randi_range(2, 6)
		b.pedigree = rng.randi_range(84, 99)
		b.appeal = clampi(int(b.appeal) + 25, 20, 99)
	elif rng.randf() < 0.16 + tier * 0.2:
		b.am_wins = rng.randi_range(45, 140)
		b.am_losses = rng.randi_range(4, 25)
		b.am_medal = ["", "", "Bronze", "Silver"][rng.randi() % 4]
		b.am_titles = rng.randi_range(0, 3)
		b.pedigree = rng.randi_range(58, 82)
	else:
		b.am_wins = rng.randi_range(3, 55)
		b.am_losses = rng.randi_range(2, 30)
		b.pedigree = clampi(int(round(float(b.am_wins) * 0.7 - float(b.am_losses) * 0.5 + tier * 25.0)), 3, 62)
	b.points = seed_canvas_points(b)
	b["boxrec_points"] = seed_boxrec(b)
	next_id += 1
	if age >= 23:
		var fights = rng.randi_range(6, 30)
		var win_rate = clampf(0.35 + tier * 0.55, 0.1, 0.95)
		b.wins = int(round(fights * win_rate))
		b.losses = fights - b.wins
		# Protected prospects and elite talents often reach the top unbeaten.
		if (tier > 0.72 and rng.randf() < 0.45) or (age <= 24 and tier > 0.5 and rng.randf() < 0.35):
			b.wins = fights; b.losses = 0
		b.kos = int(round(b.wins * clampf((float(attrs.power) - 34.0) / 92.0, 0.02, 0.72))) # decision merchants keep low KO counts
		b.points = seed_canvas_points(b)
		b["boxrec_points"] = seed_boxrec(b)
		# seeded bout history so the record page is full from day one
		var kos_left = int(b.kos)
		var wk = rng.randi_range(1, 52)
		var yr = year - int(fights / 3) - 1
		for i in fights:
			var won = i < int(b.wins)
			# PTS (referee's decision) belongs to short early-career
			# bouts on small shows and is rare; most go UD/SD/MD.
			var early_bout = i < 6
			var method = "Points" if early_bout and rng.randf() < 0.18 else ["Unanimous Decision", "Unanimous Decision", "Unanimous Decision", "Split Decision", "Majority Decision"][rng.randi() % 5]
			var sched = 4 if i < 3 else (6 if i < 7 else (8 if i < 12 else (10 if i < 18 else 12)))
			var rnd = sched if method.ends_with("Decision") or method == "Points" else rng.randi_range(1, sched)
			if won and kos_left > 0 and rng.randf() < 0.7:
				method = "KO" if rng.randf() < 0.5 else "TKO"
				rnd = rng.randi_range(1, sched)
				kos_left -= 1
			elif not won and rng.randf() < 0.3:
				method = "TKO"
				rnd = rng.randi_range(1, sched)
			var opp_nation = String(NATIONS[rng.randi() % NATIONS.size()])
			if i == 0: b["debut_year"] = yr
			b.history.append({"opp_id": -1, "opp_name": random_name(opp_nation), "opp_nation": opp_nation,
				"opp_w": (rng.randi_range(0, 6) if i < 8 else rng.randi_range(1, int(4.0 + tier * 30.0))) if won else rng.randi_range(6, 32), "opp_l": (rng.randi_range(4, 22) if i < 8 else rng.randi_range(0, int(16.0 - tier * 12.0))) if won else rng.randi_range(0, 8), "opp_d": rng.randi_range(0, 2),
				"result": "W" if won else "L", "method": method, "round": rnd, "rounds_total": sched,
				"week": wk, "year": yr, "title": sched == 12 and rng.randf() < 0.3, "div": DIVISIONS[div],
				"venue": city_for(opp_nation), "belts": [], "purse": 0, "scores": "", "referee": "",
				"weight_kg": float(b.weight_kg) + rng.randf_range(-0.8, 0.8),
				"opp_weight_kg": float(b.weight_kg) + rng.randf_range(-1.5, 1.5),
				"notes": "Pro debut." if i == 0 else ""})
			wk += rng.randi_range(6, 20)
			if wk > 52: wk -= 52; yr += 1
		# chronological: debut first, form dots read in order
	_ensure_v38(b)
	return b

## v3.6 generated club journeyman: capped attributes/potential/appeal and
## a losing record, so he is a learning fight and an undercard living,
## never a champion in waiting. Points are capped too (see apply_result).
func make_journeyman(div: int, gender: String = "M", nation_override: String = "") -> Dictionary:
	var b = make_boxer(div, rng.randf_range(0.02, 0.30), rng.randi_range(23, 38), nation_override)
	b["generated_journeyman"] = true
	b["gender"] = gender
	if gender == "F":
		b["name"] = FEMALE_FIRST[rng.randi() % FEMALE_FIRST.size()] + " " + surname_of(String(b.name))
		b["height_cm"] = float(b.height_cm) - 8.0
	for k in b.attrs.keys():
		b.attrs[k] = mini(int(b.attrs[k]), 66)
	b["potential"] = mini(int(b.potential), 62)
	b["peak_age"] = mini(int(b.peak_age), 30)
	b["appeal"] = rng.randi_range(8, 38)
	b["pedigree"] = mini(int(b.pedigree), 40)
	b["am_medal"] = ""
	# A journeyman's record: busy, brave, more losses than wins.
	if int(b.losses) <= int(b.wins):
		var extra = int(b.wins) - int(b.losses) + rng.randi_range(1, 6)
		b.losses = int(b.losses) + extra
		for i in extra:
			b.history.append({"opp_id": -1, "opp_name": random_name(String(NATIONS[rng.randi() % NATIONS.size()])),
				"opp_nation": String(b.nation), "opp_w": rng.randi_range(6, 24), "opp_l": rng.randi_range(0, 6), "opp_d": 0,
				"result": "L", "method": ["Unanimous Decision", "Points", "TKO"][rng.randi() % 3],
				"round": rng.randi_range(4, 8), "rounds_total": 8, "week": rng.randi_range(1, 52),
				"year": year - rng.randi_range(0, 3), "title": false, "div": DIVISIONS[div],
				"venue": city_for(String(b.nation)), "belts": [], "purse": 0, "scores": "", "referee": "",
				"weight_kg": float(b.weight_kg), "opp_weight_kg": float(b.weight_kg), "notes": ""})
	if b.history.size() > 20: b.history = b.history.slice(b.history.size() - 20) # sample, keeps saves lean
	b.kos = mini(int(b.kos), int(b.wins) / 2)
	b["points"] = minf(seed_canvas_points(b), 26.0)
	b["boxrec_points"] = 0.0 # unrated: beating him pays almost nothing
	b["circuit"] = rng.randi_range(0, 1)
	return b


## --- v4.0 local scene -------------------------------------------------
## Every division needs enough men and women around home for a Regional
## fighter to build a record. Generated, Mixed and Real + Journeymen
## careers top thin division-region cells up with club fighters. Pure
## Real never invents a fighter; circuit_allows() lets its Regional men
## travel to neighbouring real scenes instead.
func nations_in_region(region: String) -> Array:
	var out: Array = []
	for nation in NATION_REGION.keys():
		if String(NATION_REGION[nation]) == region: out.append(String(nation))
	return out

func local_pool_count(div: int, region: String, gender: String = "M") -> int:
	var n = 0
	for b in boxers:
		if int(b.div) == div and not b.retired and String(b.get("region", "")) == region and String(b.get("gender", "M")) == gender:
			n += 1
	return n

func ensure_local_scene() -> int:
	if is_real_mode(): return 0
	var added = 0
	var genders: Array = ["M"]
	if women_mode() != "Off": genders.append("F")
	for d in DIVISIONS.size():
		for region in REGIONS:
			var nations = nations_in_region(region)
			if nations.is_empty(): continue
			for gender in genders:
				var target = 6 if gender == "M" else 4
				while local_pool_count(d, region, gender) < target:
					var nation = String(nations[rng.randi() % nations.size()])
					var local = make_journeyman(d, gender, nation)
					local["region"] = region
					local["circuit"] = rng.randi_range(0, 1)
					local["contract_weeks"] = 0
					local["promoter_id"] = -1
					local["free_agent_since"] = abs_week()
					local["pro_since_abs"] = abs_week() - rng.randi_range(26, 260)
					for body in bodies() + ["RING"]:
						local.body_points[body] = minf(float(local.points) + rng.randf_range(-8.0, 8.0), 30.0)
					boxers.append(local)
					added += 1
	if added > 0:
		_index_dirty = true
		_rank_cache.clear(); _rank_of_cache.clear(); _ovr_cache.clear(); _rank_cache_week = -999
	return added

func local_offer_score(mine: Dictionary, opp: Dictionary) -> float:
	var mine_region = String(mine.get("region", region_of(String(mine.nation))))
	var opp_region = String(opp.get("region", region_of(String(opp.nation))))
	if String(mine.nation) == String(opp.nation): return 90.0
	if mine_region == opp_region: return 70.0
	if (REGION_NEIGHBOURS.get(mine_region, []) as Array).has(opp_region): return 35.0
	return 0.0

## --- Real boxers -----------------------------------------------------
## Rows: Name|Nation|Div|Birth|Debut|LastActive|Rating|Power|Speed|Chin|
## Style|Stance|HeightCm|ReachCm|AmWins|AmLosses|Medal|Nickname|KOs|Wins|Losses
static func parse_real_row(row: String) -> Dictionary:
	var p = row.split("|")
	if p.size() < 21: return {}
	return {"name": p[0], "nation": p[1], "div": int(p[2]), "birth": int(p[3]),
		"debut": int(p[4]), "last": int(p[5]), "rating": int(p[6]), "power": int(p[7]),
		"speed": int(p[8]), "chin": int(p[9]), "style": p[10], "stance": p[11],
		"height": float(p[12]), "reach": float(p[13]), "am_wins": int(p[14]),
		"am_losses": int(p[15]), "medal": p[16], "nick": p[17], "kos": int(p[18]),
		"wins": int(p[19]), "losses": int(p[20]), "draws": int(p[21]) if p.size() > 21 else 0}

static func real_rows() -> Array:
	var out: Array = []
	for row in RealData.ROWS:
		var r = parse_real_row(String(row))
		if not r.is_empty(): out.append(r)
	return out

## Real men active (or about to debut) in the chosen start year.
static func real_active(start_year: int) -> Array:
	var out: Array = []
	for r in real_rows():
		var age = start_year - int(r.birth)
		if int(r.debut) <= start_year + 3 and int(r.last) >= start_year - 3 and age >= 16 and age <= 46:
			out.append(r)
	return out

static func era_of_year(y: int) -> String:
	for era in ERAS:
		var rg: Array = ERA_RANGES[era]
		if y >= int(rg[0]) and y <= int(rg[1]): return era
	return "2020-2026"

func make_real_boxer(r: Dictionary, start_year: int) -> Dictionary:
	var div = clampi(int(r.div), 0, DIVISIONS.size() - 1)
	var age = clampi(start_year - int(r.birth), 16, 50)
	var rating = int(r.rating)
	var tier = clampf(float(rating - 38) / 48.0, 0.02, 0.99)
	var b = make_boxer(div, tier, maxi(age, 19), String(r.nation) if NATIONS.has(String(r.nation)) else "")
	b["name"] = String(r.name)
	b["real"] = true
	b["real_name"] = String(r.name)
	b["nation"] = String(r.nation)
	b["region"] = region_of(String(r.nation))
	b["age"] = age
	b["nick"] = String(r.nick)
	b["stance"] = String(r.stance)
	if float(r.height) > 0: b["height_cm"] = float(r.height)
	if float(r.reach) > 0: b["reach_cm"] = float(r.reach)
	b["peak_age"] = 28
	b["potential"] = clampi(rating + 2, 40, 99)
	b["appeal"] = clampi(30 + (rating - 45) * 2, 15, 99)
	# Attributes anchored on the man's real rating/power/speed/chin, with
	# style shaping the rest. Age bends speed/stamina/chin off peak.
	var age_pen = 0
	if age > 32: age_pen = (age - 32) * 2
	elif age < 21: age_pen = (21 - age) * 2
	var a: Dictionary = b.attrs
	a["power"] = clampi(int(r.power), 15, 99)
	a["speed"] = clampi(int(r.speed) - age_pen, 15, 99)
	a["chin"] = clampi(int(r.chin) - age_pen / 2, 15, 99)
	a["stamina"] = clampi(rating + rng.randi_range(-6, 6) - age_pen, 15, 99)
	a["defence"] = clampi(rating + rng.randi_range(-8, 8), 15, 99)
	a["ring_iq"] = clampi(rating + rng.randi_range(-6, 9), 15, 99)
	a["jab"] = clampi(rating + rng.randi_range(-9, 9), 15, 99)
	a["footwork"] = clampi(int(r.speed) + rng.randi_range(-9, 5) - age_pen, 15, 99)
	a["toughness"] = clampi(int(r.chin) + rng.randi_range(-6, 8), 15, 99)
	match String(r.style):
		"Swarmer":
			a["aggression"] = rng.randi_range(78, 95); a["stamina"] = clampi(int(a.stamina) + 8, 15, 99)
		"Slugger":
			a["aggression"] = rng.randi_range(65, 88); a["defence"] = clampi(int(a.defence) - 10, 15, 99)
		"Outboxer":
			a["aggression"] = rng.randi_range(35, 58); a["footwork"] = clampi(int(a.footwork) + 8, 15, 99); a["jab"] = clampi(int(a.jab) + 8, 15, 99)
		"Counterpuncher":
			a["aggression"] = rng.randi_range(40, 62); a["defence"] = clampi(int(a.defence) + 8, 15, 99); a["ring_iq"] = clampi(int(a.ring_iq) + 6, 15, 99)
		_:
			a["aggression"] = rng.randi_range(55, 78)
	a["strength"] = clampi(int(a.power) + rng.randi_range(-6, 8), 15, 99)
	a["hand_speed"] = clampi(int(a.speed) + rng.randi_range(-5, 8), 15, 99)
	a["guarding"] = clampi(int(a.defence) + rng.randi_range(-8, 6), 15, 99)
	a["cunning"] = clampi(int(a.ring_iq) + rng.randi_range(-6, 8), 15, 99)
	for k in ["dexterity", "agility", "reflexes", "cross", "hook", "uppercut"]:
		a[k] = clampi(rating + rng.randi_range(-10, 10), 15, 99)
	b.personality["aggression"] = int(a.aggression)
	# Amateur pedigree as recorded.
	b["am_wins"] = int(r.am_wins); b["am_losses"] = int(r.am_losses)
	b["am_medal"] = String(r.medal)
	b["pedigree"] = 92 if String(r.medal) == "Gold" else (84 if String(r.medal) != "" else clampi(int(r.am_wins) / 2, 5, 75))
	# Record seeded to the start year: the share of his real career
	# already fought by then.
	var span = maxi(1, int(r.last) - int(r.debut) + 1)
	var done_years = clampi(start_year - int(r.debut) + 1, 0, span)
	var frac = float(done_years) / float(span)
	if int(r.debut) >= start_year: frac = 0.0 # debut year: just left the amateurs, 0-0
	b["wins"] = int(round(float(r.wins) * frac))
	b["losses"] = int(round(float(r.losses) * frac))
	b["kos"] = mini(int(b.wins), int(round(float(r.kos) * frac)))
	b["draws"] = int(round(float(r.get("draws", 0)) * frac))
	# Trim/keep seeded history to roughly his real bout count so far.
	var want_hist = int(b.wins) + int(b.losses)
	while b.history.size() > want_hist and not b.history.is_empty():
		b.history.pop_back()
	b["points"] = seed_canvas_points(b)
	b["earnings"] = int(maxf(0.0, float(rating - 55)) * float(maxi(1, int(b.wins))) * 9000.0)
	b["boxrec_points"] = seed_boxrec(b)
	b["debut_year"] = int(r.debut)
	if int(r.debut) >= start_year:
		b["history"] = []
		b["earnings"] = 0
		b["points"] = seed_canvas_points(b)
		b["boxrec_points"] = seed_boxrec(b)
	return b

func generate_world(per_division: int = 40, career_settings: Dictionary = {}) -> void:
	apply_settings(career_settings)
	year = int(settings.start_year)
	week = 1
	ppv_counter = 0
	boxers.clear(); champions.clear(); news.clear(); cards.clear(); tournaments.clear(); mandatories.clear()
	booked_bouts.clear(); offers.clear(); next_bout_id = 1
	_generate_promoters()
	var rmode = roster_mode()
	var real_by_div: Dictionary = {}
	if rmode != "Generated":
		for r in real_active(year):
			var rd = clampi(int(r.div), 0, DIVISIONS.size() - 1)
			if not real_by_div.has(rd): real_by_div[rd] = []
			real_by_div[rd].append(r)
		for rd in real_by_div.keys():
			(real_by_div[rd] as Array).sort_custom(func(x, y): return int(x.rating) > int(y.rating))
	for d in DIVISIONS.size():
		var pool_size = int(DIV_POOL[d]) if per_division == 40 else per_division
		var reals: Array = real_by_div.get(d, [])
		if rmode == "Real":
			# ALL real (v1.9): every man is a real boxer of the era, no
			# generated fill anywhere. Thin early divisions stay thin and
			# honest; the journeyman database carries the undercards.
			for r in reals:
				boxers.append(make_real_boxer(r, year))
		elif rmode == "Real + Journeymen":
			# v3.6: every real man of the era, then generated club
			# journeymen underneath until the division is rich-deep.
			for r in reals:
				boxers.append(make_real_boxer(r, year))
			var target_j = maxi(pool_size, reals.size() + mini(40, pool_size))
			for i in maxi(0, target_j - reals.size()):
				boxers.append(make_journeyman(d, "M"))
		elif rmode == "Mixed":
			var take = mini(reals.size(), pool_size)
			for i in take:
				boxers.append(make_real_boxer(reals[i], year))
			for i in pool_size - take:
				var tier2 = clampf(0.85 - float(i) / float(maxi(1, pool_size)) + rng.randf_range(-0.08, 0.08), 0.02, 0.95)
				boxers.append(make_boxer(d, tier2, rng.randi_range(19, 38)))
		else:
			for i in pool_size:
				var tier = 1.0 - float(i) / float(pool_size)
				tier = clampf(tier + rng.randf_range(-0.08, 0.08), 0.02, 0.99)
				var age = rng.randi_range(19, 38) if i > 2 else rng.randi_range(25, 34)
				boxers.append(make_boxer(d, tier, age))
	_generate_women(rmode)
	# brothers: a handful of sibling pairs, same surname and nation (never in Real mode)
	var pairs = 0
	if is_real_mode(): pairs = 99
	var tries = 0
	while pairs < 20 and tries < 400:
		tries += 1
		var a: Dictionary = boxers[rng.randi() % boxers.size()]
		var c: Dictionary = boxers[rng.randi() % boxers.size()]
		if a.id == c.id or int(a.brother_id) != -1 or int(c.brother_id) != -1: continue
		if bool(a.get("real", false)) or bool(c.get("real", false)): continue
		if String(a.get("gender", "M")) == "F" or String(c.get("gender", "M")) == "F": continue
		if absi(int(a.div) - int(c.div)) > 1: continue
		_make_brother(a, c)
		c.age = clampi(int(a.age) + rng.randi_range(-4, 4), 18, 40)
		pairs += 1
	# v3.8: seeded records are paired between real opponents in the
	# world, so a bout on one man's record is on the other man's too.
	# Unpaired seeded rows keep invented names and render greyed.
	if not zero_records_start():
		_link_seeded_records()
	if zero_records_start():
		# Everyone begins 0-0: amateur records kept, rankings by rating.
		for b in boxers:
			b.wins = 0; b.losses = 0; b.draws = 0; b.kos = 0; b.ncs = 0
			b.history = []; b.earnings = 0; b.earnings_year = 0; b.earnings_prev = 0
			b.former_champion = false; b.title_history = {}; b.accolades = []
			b.points = seed_canvas_points(b)
			b["boxrec_points"] = seed_boxrec(b)
			if is_generated_journeyman(b):
				b.points = minf(float(b.points), 26.0)
				b["boxrec_points"] = 0.0
		add_news("0️⃣ Everyone starts 0-0. Amateur records stand, professional records do not exist yet, and nobody is rated until he beats somebody: name value alone earns nothing.")
	if is_sandbox():
		add_news("🧪 SANDBOX: you control the whole sport — book any fight, strip or award belts, injure, heal, retire, transfer. The CPU still runs the sport around you.")
	for b in boxers:
		for body in bodies() + ["RING"]:
			b.body_points[body] = float(b.points) + rng.randf_range(-18.0, 18.0)
			if is_generated_journeyman(b):
				b.body_points[body] = minf(float(b.body_points[body]), 30.0)
	ensure_local_scene()
	# Circuit level by standing: the top of each division lives at world
	# level, the bottom still fights around home.
	for d in DIVISIONS.size():
		var ranked_all = rankings(d)
		for i in ranked_all.size():
			var frac = float(i) / float(maxi(1, ranked_all.size()))
			ranked_all[i].circuit = 3 if frac < 0.35 else (2 if frac < 0.55 else (1 if frac < 0.78 else 0))
			ranked_all[i].circuit = mini(int(ranked_all[i].circuit), proven_circuit_cap(ranked_all[i]))
	for d in DIVISIONS.size():
		champions[d] = {}
		var ranked0 = rankings(d)
		if ranked0.is_empty(): continue
		var used: Array = []
		for bi in bodies().size():
			var body = bodies()[bi]
			var ranked = rankings(d, body)
			# sometimes one man already holds two belts, so unification is within reach
			var pick: Dictionary = ranked[0]
			if bi > 0 and rng.randf() < 0.35:
				pick = by_id(int(champions[d][bodies()[0]]))
			elif used.has(pick.id) and ranked.size() > bi:
				pick = ranked[mini(bi, ranked.size() - 1)]
			if is_generated_journeyman(pick):
				for cand0 in ranked:
					if not is_generated_journeyman(cand0):
						pick = cand0
						break
			champions[d][body] = pick.id
			used.append(pick.id)
			_award_belt(pick, body, d, true)
		if is_real_world():
			# The Ring champion: usually the division's best man, belt or not.
			var ring_holder: Dictionary = ranked0[0]
			if is_generated_journeyman(ring_holder):
				for cand1 in ranked0:
					if not is_generated_journeyman(cand1):
						ring_holder = cand1
						break
			champions[d]["RING"] = ring_holder.id
			_award_belt(ring_holder, "RING", d, true)
		var ranked2 = rankings(d)
		for ri in REGIONAL_BELTS.size():
			# v3.1h: minor belts start below the world top 10, with men
			# who hold no world belt, so they never gatekeep from day one.
			var holder: Dictionary = ranked2[mini(11 + ri * 4, ranked2.size() - 1)]
			for cand in ranked2.slice(10):
				if not is_champion(cand) and circuit_of(cand) < 3 and not is_generated_journeyman(cand) and not cand.regional_belts.has(REGIONAL_BELTS[ri]):
					holder = cand
					break
			champions[d][REGIONAL_BELTS[ri]] = holder.id
			if not holder.regional_belts.has(REGIONAL_BELTS[ri]):
				holder.regional_belts.append(REGIONAL_BELTS[ri])
			_record_title(holder, REGIONAL_BELTS[ri], d)
		_set_mandatory(d, bodies()[rng.randi() % bodies().size()])
	_crown_women_champions()
	# Sign champions and contenders to promoters on contracts. The rest
	# start as free agents, real names included, signable by anyone.
	for pr in promoters:
		pr["stable"] = []
	var signable: Array = boxers.duplicate()
	signable.shuffle()
	for b in signable:
		var star = is_champion(b) or rank_of(b) <= 10
		if rng.randf() < (0.72 if star else 0.34):
			var pr2: Dictionary = promoters[rng.randi() % promoters.size()]
			b.promoter_id = int(pr2.id)
			b.contract_weeks = rng.randi_range(52, 156)
			b.free_agent_since = -1
			(pr2.stable as Array).append(b.id)
		else:
			b.promoter_id = -1
			b.contract_weeks = 0
			b.free_agent_since = abs_week()
	_crown_regional_champions()
	for i in 64:
		_schedule_cpu_bout(rng.randi_range(2, 9))
	if rmode != "Generated":
		var real_n = 0
		for b in boxers:
			if bool(b.get("real", false)): real_n += 1
		if rmode == "Real + Journeymen":
			add_news("🌍 Real + Journeymen roster: %d real boxers of the %s era, with a deep generated club pool underneath them in every division. Prospects learn on journeymen instead of becoming champions in three fights, and the journeymen are capped so they never take over the titles." % [real_n, String(settings.get("era", era_of_year(year)))])
		else:
			add_news("🌍 %s roster: %d real boxers of the %s era walk the rankings, champions and journeymen alike. Their ages and records are set to %d, and future greats will debut in their real years." % [rmode, real_n, String(settings.get("era", era_of_year(year))), year])
	if is_bare_knuckle():
		add_news("👊 BARE KNUCKLE: no gloves, five two-minute rounds, clinch fighting legal, cuts and knockouts everywhere. Four bodies crown BK champions in all eighteen divisions.")
	else:
		if is_real_world():
			var belt_names: Array = []
			for body in bodies(): belt_names.append(belt_label(body))
			add_news("A new era begins in %d, %s. The %s crown champions in all eighteen divisions, with The Ring champion and area titles (EBU, British/Commonwealth, NABF, OPBF and the rest) underneath." % [year, era_label(), " and ".join(belt_names) if belt_names.size() == 2 else ", ".join(belt_names)])
		else:
			add_news("A new era begins in %d, %s. Four sanctioning bodies crown champions in all eighteen divisions." % [year, era_label()])
	if not bool(settings.get("outside_life", true)):
		add_news("🕊️ Outside-life events are off in this career. The ring is the only trouble.")
	add_news("🧑‍⚖️ Referees this era: %s. Strict refs stop fights and deduct points sooner." % String(settings.ref_sensitivity))
	if is_real_world() and not promoters.is_empty():
		var pnames: Array = []
		for pr in promoters.slice(0, 4): pnames.append("%s (%s)" % [pr.name, String(pr.get("company", pr.nick))])
		add_news("🎩 %s run the sport. Contracts expire, men get released, and free agents can be signed by anyone with the money." % ", ".join(pnames))
	else:
		add_news("🎩 The big promoters are circling. Superfights, purse bids and step-aside money will follow the money.")
	add_news("📅 Bouts are booked weeks ahead. A fighter with a date cannot be challenged until he has fought.")
	if String(settings.get("start_level", "Regional")) == "Regional":
		add_news("🗺️ Regional start: your fighters begin on their home circuit, fighting men from around their region for local money. Win your way to National, Continental, then World level.")

func add_news(s: String) -> void:
	news.push_front("%s: %s" % [fmt_date(year, week), s])
	if news.size() > 80: news.resize(80)

func by_id(id: int) -> Dictionary:
	_ensure_index()
	return _id_index.get(id, {})

## v3.1: who a record-table row links to. Stored opp_id first (live and
## seeded-real bouts), exact-name fallback for older saves. Invented
## seeded names resolve to {} and render greyed, not clickable.
func resolve_record_opponent(h: Dictionary, self_id: int = -1) -> Dictionary:
	var oid = int(h.get("opp_id", -1))
	if oid != -1 and oid != self_id:
		var byid = by_id(oid)
		if not byid.is_empty(): return byid
	# v3.8: opp_id is authoritative. The old exact-name fallback linked
	# invented seeded names to real fighters who happened to share the
	# name, which is exactly the one-sided record Long reported.
	return {}

## --- v3.8 WMMA5 / Leather-inspired systems ----------------------------
## Researched from Grey Dog's forum + WMMA5 Developer's Journal and
## Leather's update history (Reddit itself was blocked): organic
## biographies and career footnotes, persona vs personality,
## marketability split, regional popularity, heat and hype gambles,
## stored call-outs with crowd interest, scouting fog with ranges and
## scout reports, walking weight and the cut, talk-to-fighter requests
## and tracked promises, a credibility ledger for your gym, fight
## excitement ratings with Fight of the Night and expanded yearly
## awards, world narratives/eras, and alumni second careers.

const PERSONAS = ["Aggressive", "Braggart", "Joker", "Quiet", "Respectful", "Annoying", "Troll"]

func _ensure_v38(b: Dictionary) -> void:
	if b.has("persona") and b.has("market"):
		return
	var p: Dictionary = b.get("personality", {})
	var temper = int(p.get("temper", 50))
	var conf = int(p.get("confidence", 50))
	var disc = int(p.get("discipline", 50))
	var persona = "Respectful"
	if temper >= 72: persona = "Aggressive"
	elif conf >= 78 and disc < 55: persona = "Braggart"
	elif temper >= 58 and disc < 42: persona = "Annoying"
	elif disc >= 72 and temper < 38: persona = "Quiet"
	elif conf >= 62 and temper < 55: persona = "Joker"
	elif disc < 30: persona = "Troll"
	b["persona"] = persona
	var appeal = int(b.get("appeal", 50))
	var agg = int((b.get("attrs", {}) as Dictionary).get("aggression", 50))
	b["market"] = {
		"charisma": clampi(appeal + rng.randi_range(-18, 18) + (14 if persona in ["Joker", "Braggart"] else 0), 5, 99),
		"menace": clampi(int(agg * 0.7) + rng.randi_range(-10, 22) + (16 if persona == "Aggressive" else 0), 5, 99),
		"interviews": clampi(conf + rng.randi_range(-20, 15) - (18 if persona == "Quiet" else 0), 5, 99),
		"aura": clampi(appeal + rng.randi_range(-22, 12), 5, 99)}
	b["heat"] = clampi(int(appeal * 0.6) + rng.randi_range(-8, 8), 0, 100)
	b["pop_home"] = clampi(appeal + rng.randi_range(4, 22), 0, 100)
	b["pop_world"] = clampi(appeal + rng.randi_range(-14, 4), 0, 100)
	if not b.has("footnotes"): b["footnotes"] = []
	b["scouted"] = int(b.get("scouted", 0))
	var div = int(b.get("div", 17)) % 100
	var limit = float(DIV_LIMITS[mini(div, DIV_LIMITS.size() - 1)])
	b["walking_kg"] = float(b.get("walking_kg", snappedf(float(b.get("weight_kg", limit)) + rng.randf_range(1.5, 7.5) + float(div) * 0.12, 0.1)))
	b["cut_skill"] = int(b.get("cut_skill", clampi(disc + rng.randi_range(-22, 22), 10, 99)))
	if not b.has("alumni_role"): b["alumni_role"] = ""
	b["hyped_until"] = int(b.get("hyped_until", -1))

func marketability(b: Dictionary) -> int:
	_ensure_v38(b)
	var m: Dictionary = b.market
	return int(round((int(m.charisma) + int(m.menace) + int(m.interviews) + int(m.aura)) / 4.0))

func add_footnote(b: Dictionary, text: String) -> void:
	_ensure_v38(b)
	var notes: Array = b.footnotes
	var line = "%d: %s" % [year, text]
	if notes.has(line): return
	notes.append(line)
	while notes.size() > 14: notes.pop_front()

## The organic biography: rewritten from live career state every time
## the profile opens, so it grows with the man.
func organic_bio(b: Dictionary) -> String:
	_ensure_v38(b)
	var parts: Array = []
	var home = String(b.get("birthplace", ""))
	var opener = "%s %s" % [flag_of(String(b.nation)), String(b.name)]
	if String(b.get("nick", "")) != "": opener += ", \"%s\"," % String(b.nick)
	opener += " is a %d-year-old %s %s from %s" % [int(b.age), String(b.get("style", "boxer")).to_lower(),
		DIVISIONS[int(b.div) % 100].to_lower(), home if home != "" else String(b.nation)]
	opener += " fighting out of %s." % String(b.get("region", region_of(String(b.nation))))
	parts.append(opener)
	if int(b.get("am_wins", 0)) + int(b.get("am_losses", 0)) > 0:
		parts.append("He turned pro after a %d-%d amateur run%s." % [int(b.am_wins), int(b.am_losses),
			" with %d amateur title(s)" % int(b.am_titles) if int(b.get("am_titles", 0)) > 0 else ""])
	var belts = belts_of(b)
	if is_undisputed(b):
		parts.append("He currently holds every world belt at %s. Undisputed." % DIVISIONS[int(b.div) % 100])
	elif not belts.is_empty():
		parts.append("He currently holds the %s %s title." % [belt_labels(belts, b), DIVISIONS[int(b.div) % 100]])
	elif not (b.get("title_history", {}) as Dictionary).is_empty():
		parts.append("A former world champion, he has held %d title(s) across his career." % (b.title_history as Dictionary).size())
	# The rival who defines him: most-faced opponent on the record.
	var faced: Dictionary = {}
	for h in b.history:
		var nm = String(h.get("opp_name", ""))
		if nm == "": continue
		if not faced.has(nm): faced[nm] = [0, 0, 0]
		faced[nm][0] = int(faced[nm][0]) + 1
		if String(h.result) == "W": faced[nm][1] = int(faced[nm][1]) + 1
		elif String(h.result) == "L": faced[nm][2] = int(faced[nm][2]) + 1
	var rival = ""
	var rival_n = 1
	for nm in faced.keys():
		if int(faced[nm][0]) > rival_n:
			rival_n = int(faced[nm][0]); rival = String(nm)
	if rival != "":
		parts.append("His defining rivalry is with %s: %d meetings, %d-%d in the series." % [rival, rival_n, int(faced[rival][1]), int(faced[rival][2])])
	if int(b.get("comebacks", 0)) > 0:
		parts.append("He has already retired and come back %d time(s). The sport keeps calling him." % int(b.comebacks))
	parts.append("Persona: %s. Marketability %d, heat %d. %s" % [String(b.persona), marketability(b), int(b.heat),
		"A hometown hero, bigger at home than abroad." if int(b.pop_home) - int(b.pop_world) >= 18 else
		("A travelling attraction, known everywhere." if int(b.pop_world) >= 70 else "Still building a name beyond his own region.")])
	if bool(b.retired) and String(b.get("alumni_role", "")) != "":
		parts.append("Since retiring he works as %s." % String(b.alumni_role))
	return " ".join(parts)

## --- Scouting fog ------------------------------------------------------
## Your own men are known exactly. Everyone else is a range that
## narrows as he fights in public and as your scout watches him.
func scout_level(b: Dictionary) -> int:
	if bool(b.get("mine", false)): return 10
	_ensure_v38(b)
	var lvl = int(b.get("scouted", 0)) + int(staff.get("scout", 0))
	lvl += mini(4, (int(b.wins) + int(b.losses)) / 6)
	if is_champion(b): lvl += 2
	return clampi(lvl, 0, 10)

func attr_range(b: Dictionary, key: String) -> Array:
	var val = int((b.attrs as Dictionary).get(key, 50))
	var lvl = scout_level(b)
	if lvl >= 10: return [val, val]
	var width = maxi(2, 26 - lvl * 3)
	# Stable per-fighter offset so the band does not jitter between visits.
	var seed_off = (int(b.id) * 31 + key.length() * 17) % maxi(1, width / 2)
	var lo = clampi(val - width / 2 + seed_off - width / 4, 5, 99)
	return [lo, clampi(lo + width, 5, 99)]

func scout_report(b: Dictionary) -> String:
	_ensure_v38(b)
	var lvl = scout_level(b)
	var best_key = ""
	var best_val = -1
	var weak_key = ""
	var weak_val = 200
	for k in ATTRS:
		var v = int(b.attrs.get(k, 50))
		if v > best_val: best_val = v; best_key = k
		if v < weak_val: weak_val = v; weak_key = k
	var danger = "His %s is the danger" % best_key.replace("_", " ") if lvl >= 3 else "Too little footage to name his main weapon"
	var hole = "Test his %s" % weak_key.replace("_", " ") if lvl >= 5 else "His weaknesses are still guesswork"
	var cut = float(b.walking_kg) - float(b.weight_kg)
	var weight_line = "Walks around %.1f kg, cutting %.1f kg (%s at it)." % [float(b.walking_kg), cut,
		"a professional" if int(b.cut_skill) >= 70 else ("erratic" if int(b.cut_skill) < 45 else "capable")]
	return "Scout level %d/10. %s. %s. %s Persona %s, heat %d." % [lvl, danger, hole, weight_line, String(b.persona), int(b.heat)]

func scout_fighter(b: Dictionary) -> Dictionary:
	_ensure_v38(b)
	var cost = 8000 + overall(b) * 250
	if money < cost: return {"ok": false, "reason": "Scouting %s costs £%d. Not enough money." % [String(b.name), cost]}
	if scout_level(b) >= 10: return {"ok": false, "reason": "You already know %s inside out." % String(b.name)}
	money -= cost
	b.scouted = clampi(int(b.scouted) + 2, 0, 8)
	add_news("🔭 Your scout files a report on %s %s (knowledge now %d/10)." % [flag_of(String(b.nation)), String(b.name), scout_level(b)])
	return {"ok": true, "cost": cost}

## --- Heat, hype gambles, call-outs ------------------------------------
func hype_fighter(b: Dictionary) -> Dictionary:
	_ensure_v38(b)
	var cost = 15000 + int(b.appeal) * 600
	if money < cost: return {"ok": false, "reason": "A hype campaign for %s costs £%d." % [String(b.name), cost]}
	if abs_week() <= int(b.hyped_until): return {"ok": false, "reason": "%s is already being hyped. Now he has to deliver." % String(b.name)}
	money -= cost
	b.hyped_until = abs_week() + 16
	b.heat = clampi(int(b.heat) + 12, 0, 100)
	b.hype = int(b.get("hype", 0)) + 8
	add_news("📣 HYPE: %s %s is being pushed hard. Win and his stock soars. Lose to a nobody and the fall is public." % [flag_of(String(b.nation)), String(b.name)])
	return {"ok": true, "cost": cost}

func callout_interest(x: Dictionary, y: Dictionary) -> int:
	_ensure_v38(x); _ensure_v38(y)
	var v = int((int(x.heat) + int(y.heat)) / 2.0) + bout_stars(x, y) * 7
	if opinion_of(x, y.id) <= -1 or opinion_of(y, x.id) <= -1: v += 18
	if is_champion(x) or is_champion(y): v += 12
	return clampi(v, 0, 100)

func accept_callout(cid: int) -> Dictionary:
	for c in callouts:
		if int(c.id) != cid: continue
		var from_b = by_id(int(c.from_id)); var to_b = by_id(int(c.to_id))
		if from_b.is_empty() or to_b.is_empty(): return {"ok": false, "reason": "That call-out has gone cold."}
		var mine = to_b if bool(to_b.mine) else from_b
		var opp = from_b if bool(to_b.mine) else to_b
		if not bool(mine.mine): return {"ok": false, "reason": "Neither man is yours to book."}
		var res = book_bout(mine, opp, 6)
		if bool(res.get("ok", false)):
			callouts.erase(c)
			add_news("🔥 CALL-OUT ANSWERED: %s vs %s is booked. The crowd asked for it and got it." % [String(mine.name), String(opp.name)])
		return res
	return {"ok": false, "reason": "Call-out not found."}

## --- Credibility ledger -------------------------------------------------
func credibility_add(delta: float, text: String) -> void:
	credibility = clampf(credibility + delta, 0.0, 100.0)
	credibility_ledger.append({"delta": delta, "text": text, "abs": abs_week(), "year": year})
	while credibility_ledger.size() > 24: credibility_ledger.pop_front()

func credibility_mult() -> float:
	return 0.85 + credibility / 333.0 # 50 -> ~1.0, 100 -> 1.15, 0 -> 0.85

## --- Talk to fighter: requests and promises -----------------------------
func _make_fighter_request() -> void:
	var mine: Array = []
	for b in boxers:
		if bool(b.mine) and not bool(b.retired): mine.append(b)
	if mine.is_empty(): return
	var b: Dictionary = mine[rng.randi() % mine.size()]
	for r in fighter_requests:
		if int(r.boxer_id) == int(b.id): return # one open ask per man
	_ensure_v38(b)
	var kinds: Array = ["activity", "purse", "weight"]
	if rank_of(b) <= 15 and not is_champion(b): kinds.append("title")
	var rivals: Array = []
	for h in b.history:
		if String(h.result) == "L" and int(h.get("opp_id", -1)) > 0:
			var rb = by_id(int(h.opp_id))
			if not rb.is_empty() and not rb.retired and not bool(rb.mine): rivals.append(rb)
	if not rivals.is_empty(): kinds.append("rematch")
	var kind = String(kinds[rng.randi() % kinds.size()])
	var target_id = -1
	var text = ""
	match kind:
		"title": text = "%s wants a title shot within six months. \"I have earned it. Book it or watch me walk.\"" % String(b.name)
		"rematch":
			var rb2: Dictionary = rivals[rng.randi() % rivals.size()]
			target_id = int(rb2.id)
			text = "%s wants the rematch with %s. \"That loss sits on my record. Let me fix it.\"" % [String(b.name), String(rb2.name)]
		"weight": text = "%s wants to move division. The cut is killing him, or the men up there are calling. Either way he wants out of %s." % [String(b.name), DIVISIONS[int(b.div) % 100]]
		"purse": text = "%s wants a pay rise and a bonus for his next win. \"The gate knows my name now. Pay like it.\"" % String(b.name)
		_: text = "%s wants to stay busy: a fight booked inside three months, no long layoff." % String(b.name)
	fighter_requests.append({"id": next_request_id, "boxer_id": int(b.id), "kind": kind,
		"target_id": target_id, "text": text, "abs": abs_week(), "from_div": int(b.div)})
	next_request_id += 1
	add_news("🗣️ %s" % text)

func respond_request(rid: int, how: String) -> Dictionary:
	for r in fighter_requests.duplicate():
		if int(r.id) != rid: continue
		var b = by_id(int(r.boxer_id))
		fighter_requests.erase(r)
		if b.is_empty(): return {"ok": false, "reason": "He has left the gym."}
		if how == "refuse":
			b.morale = clampi(int(b.morale) - 8, 0, 100)
			add_news("🗣️ You turn %s down flat. He nods, says nothing, and remembers." % String(b.name))
			return {"ok": true}
		var weeks = 26 if how == "promise" else 13
		if String(r.kind) == "purse":
			var bonus = 20000 + int(b.appeal) * 800
			if money < bonus: return {"ok": false, "reason": "His bonus would be £%d. Not enough money." % bonus}
			money -= bonus
			b.morale = clampi(int(b.morale) + 10, 0, 100)
			b.earnings = int(b.earnings) + bonus
			add_news("💷 %s gets his £%d bonus. Happy fighter, happy camp." % [String(b.name), bonus])
			return {"ok": true}
		promises.append({"boxer_id": int(b.id), "kind": String(r.kind), "target_id": int(r.target_id),
			"from_div": int(r.from_div), "deadline_abs": abs_week() + weeks, "text": String(r.text)})
		b.morale = clampi(int(b.morale) + 4, 0, 100)
		add_news("🤝 You %s %s: %s Deadline %s." % ["promise" if how == "promise" else "agree with", String(b.name),
			String(r.kind).replace("_", " "), fmt_date_abs(abs_week() + weeks)])
		return {"ok": true}
	return {"ok": false, "reason": "Request not found."}

func _promise_fulfilled(p: Dictionary, b: Dictionary) -> bool:
	match String(p.kind):
		"title":
			var bout = booked_bout_of(b)
			if not bout.is_empty() and not (bout.get("stakes", []) as Array).is_empty(): return true
			return is_champion(b)
		"rematch":
			var bout2 = booked_bout_of(b)
			if not bout2.is_empty() and int(p.target_id) in [int(bout2.a), int(bout2.b)]: return true
			for h in b.history:
				if int(h.get("opp_id", -1)) == int(p.target_id) and int(h.year) * 52 + int(h.week) > abs_week() - 60: return true
			return false
		"weight": return int(b.div) != int(p.from_div)
		"activity":
			if int(b.get("booked_bout", -1)) != -1: return true
			return abs_week() - int(b.get("last_fight_abs", -999)) <= 13
		_: return false

func _promises_week() -> void:
	for p in promises.duplicate():
		var b = by_id(int(p.boxer_id))
		if b.is_empty() or bool(b.retired):
			promises.erase(p); continue
		if _promise_fulfilled(p, b):
			promises.erase(p)
			b.morale = clampi(int(b.morale) + 9, 0, 100)
			b.commitment = clampi(int(b.commitment) + 6, 0, 100)
			add_news("🤝 Promise kept to %s. Loyalty like that survives a better offer." % String(b.name))
		elif abs_week() > int(p.deadline_abs):
			promises.erase(p)
			b.morale = clampi(int(b.morale) - 16, 0, 100)
			b.commitment = clampi(int(b.commitment) - 10, 0, 100)
			credibility_add(-2.0, "Broke a promise to %s" % String(b.name))
			add_news("💔 You broke your promise to %s. The whole gym heard about it." % String(b.name))
	# Stale unanswered requests sour on their own.
	for r in fighter_requests.duplicate():
		if abs_week() - int(r.abs) > 10:
			fighter_requests.erase(r)
			var b2 = by_id(int(r.boxer_id))
			if not b2.is_empty():
				b2.morale = clampi(int(b2.morale) - 5, 0, 100)
				add_news("🗣️ %s stops asking. Being ignored answers the question." % String(b2.name))

## --- Fight excitement, heat/popularity consequences, awards ------------
func bout_excitement(f: Dictionary, a: Dictionary, b: Dictionary, winner: int, method: String) -> int:
	var v = 28.0
	v += float(int(f.get("kd_a", 0)) + int(f.get("kd_b", 0))) * 11.0
	if method in ["KO", "TKO", "RTD"]: v += 16.0
	if int(f.round) >= int(f.rounds_total) - 1: v += 8.0 # went deep
	var totals = judge_totals(f)
	if not totals.is_empty():
		var margin = 0.0
		for t in totals: margin += absf(float(int(t[0]) - int(t[1])))
		margin /= float(totals.size())
		v += clampf(14.0 - margin * 1.6, 0.0, 14.0) # close cards thrill
	v += float(bout_stars(a, b)) * 4.0
	if winner == -1 and method != "NC": v += 6.0 # a good draw is a war
	return clampi(int(round(v)), 5, 100)

func _v38_after_bout(f: Dictionary, a: Dictionary, b: Dictionary, winner: int, method: String, excitement: int, title: bool) -> void:
	_ensure_v38(a); _ensure_v38(b)
	# Heat and popularity move with marketability; hype gambles pay or crater.
	for x in [a, b]:
		var other = b if int(x.id) == int(a.id) else a
		var won = winner == int(x.id)
		var lost = winner != -1 and not won
		var hyped = abs_week() <= int(x.hyped_until)
		var mkt = 0.6 + float(marketability(x)) / 125.0
		if won:
			var gain = int(round((4.0 + float(excitement) / 14.0) * mkt)) * (2 if hyped else 1)
			x.heat = clampi(int(x.heat) + gain, 0, 100)
			x.pop_world = clampi(int(x.pop_world) + int(round(gain * 0.55)), 0, 100)
			x.pop_home = clampi(int(x.pop_home) + int(round(gain * 0.8)), 0, 100)
			if hyped:
				x.hyped_until = -1
				add_news("📣 HYPE PAID OFF: %s delivered. His stock soars." % String(x.name))
			if method in ["KO", "TKO", "RTD"] and int(x.kos) > 0 and int(x.kos) % 10 == 0:
				add_footnote(x, "Reached %d career knockouts, stopping %s." % [int(x.kos), String(other.name)])
			if title and (x.title_history as Dictionary).size() == 1:
				add_footnote(x, "Won his first world title, beating %s." % String(other.name))
			if overall(other) - overall(x) >= 7:
				add_footnote(x, "Shocked the sport, upsetting %s." % String(other.name))
				_track_year_candidate("upset", excitement + (overall(other) - overall(x)) * 3, x, other, method)
		elif lost:
			var drop = int(round((3.0 + float(100 - excitement) / 25.0))) * (2 if hyped and overall(other) < overall(x) - 4 else 1)
			x.heat = clampi(int(x.heat) - drop, 0, 100)
			x.pop_world = clampi(int(x.pop_world) - int(round(drop * 0.4)), 0, 100)
			if hyped:
				x.hyped_until = -1
				add_news("📣 HYPE BACKFIRED: %s was pushed hard and lost. The fall is public." % String(x.name))
			if method in ["Split Decision", "Majority Decision"]:
				add_footnote(x, "Lost a disputed %s to %s. Many scored it his way." % [method.to_lower(), String(other.name)])
		else:
			x.heat = clampi(int(x.heat) + int(round(float(excitement) / 22.0)), 0, 100)
		x.scouted = clampi(int(x.scouted) + (1 if excitement >= 65 or title else 0), 0, 8)
	# Credibility: your matchmaking is judged in public.
	if bool(a.mine) or bool(b.mine):
		var mine = a if bool(a.mine) else b
		var opp = b if bool(a.mine) else a
		if title and rank_of(opp) <= 12:
			credibility_add(1.6, "%s in a real title fight" % String(mine.name))
		elif rank_of(mine) <= 12 and not is_rated(opp) and int(mine.wins) >= 10:
			credibility_add(-1.8, "Soft touch for %s" % String(mine.name))
		elif excitement >= 78:
			credibility_add(1.0, "%s in a thriller" % String(mine.name))
	# Awards tracking and Fight of the Night.
	_track_year_candidate("fight", excitement, a, b, method)
	if method in ["KO", "TKO", "RTD"] and winner != -1:
		var w = a if winner == int(a.id) else b
		var l = b if winner == int(a.id) else a
		_track_year_candidate("ko", excitement + maxi(0, 8 - int(f.round)) * 2, w, l, method)
	if excitement > int(week_best_fight.get("excitement", 0)):
		week_best_fight = {"excitement": excitement, "a_id": int(a.id), "b_id": int(b.id), "method": method}

func _track_year_candidate(kind: String, score: int, x: Dictionary, y: Dictionary, method: String) -> void:
	var cur: Dictionary = year_candidates.get(kind, {})
	if score > int(cur.get("score", 0)):
		year_candidates[kind] = {"score": score, "x_id": int(x.id), "y_id": int(y.id),
			"x_name": String(x.name), "y_name": String(y.name), "method": method, "year": year}

func _fight_of_the_night() -> void:
	if int(week_best_fight.get("excitement", 0)) >= 72:
		var x = by_id(int(week_best_fight.a_id)); var y = by_id(int(week_best_fight.b_id))
		if not x.is_empty() and not y.is_empty():
			for z in [x, y]:
				z.earnings = int(z.earnings) + 25000
				z.earnings_year = int(z.earnings_year) + 25000
				_ensure_v38(z)
				z.heat = clampi(int(z.heat) + 5, 0, 100)
				if bool(z.mine): money += 25000
			add_news("🔥 FIGHT OF THE NIGHT: %s vs %s (excitement %d). Both men take a £25,000 bonus. Even the loser leaves worth more." % [
				String(x.name), String(y.name), int(week_best_fight.excitement)])
	week_best_fight = {}

## --- World narratives and eras ------------------------------------------
func _world_narrative() -> void:
	if abs_week() < int(world_era.get("until_abs", 0)): return
	var roll = rng.randf()
	if roll < 0.22:
		world_era = {"name": "Broadcast boom", "until_abs": abs_week() + 104, "purse_mult": 1.25, "gate_mult": 1.15}
		add_news("🌍 ERA: a broadcast bidding war breaks out. Purses and gates swell across the sport for two years.")
	elif roll < 0.40:
		world_era = {"name": "Recession", "until_abs": abs_week() + 78, "purse_mult": 0.78, "gate_mult": 0.82}
		add_news("🌍 ERA: recession bites. Sponsors pull back, purses shrink, and only real fights sell.")
	elif roll < 0.58 and not promoters.is_empty():
		var pr: Dictionary = promoters[rng.randi() % promoters.size()]
		var freed = 0
		for b in boxers:
			if int(b.get("promoter_id", -1)) == int(pr.id) and not bool(b.retired):
				release_to_free_agency(b, "%s went bankrupt" % String(pr.get("company", pr.name)))
				freed += 1
		world_era = {"name": "Promoter collapse", "until_abs": abs_week() + 52, "purse_mult": 1.0, "gate_mult": 1.0}
		add_news("🌍 ERA: %s (%s) goes bankrupt. %d fighters hit free agency overnight. The market is open." % [String(pr.name), String(pr.get("company", pr.nick)), freed])
	elif roll < 0.78:
		var nation = String(NATIONS[rng.randi() % NATIONS.size()])
		world_era = {"name": "Golden generation: %s" % nation, "until_abs": abs_week() + 104, "purse_mult": 1.05, "gate_mult": 1.0}
		add_news("🌍 ERA: %s produces a golden generation. Watch their prospects flood the rankings." % nation)
	else:
		world_era = {"name": "Steady years", "until_abs": abs_week() + 104, "purse_mult": 1.0, "gate_mult": 1.0}
		add_news("🌍 The sport settles into steady years. No boom, no crash. Just boxing.")

func era_purse_mult() -> float: return float(world_era.get("purse_mult", 1.0))
func era_gate_mult() -> float: return float(world_era.get("gate_mult", 1.0))

## --- Alumni second careers ----------------------------------------------
func _assign_alumni_role(b: Dictionary) -> void:
	_ensure_v38(b)
	if String(b.alumni_role) != "" and int(b.get("retirements", 1)) >= 2: return
	var iq = int(b.attrs.get("ring_iq", 50))
	var role = "a pundit on the broadcasts"
	if iq >= 78: role = "a trainer, teaching the craft he mastered"
	elif int(b.attrs.get("chin", 50)) >= 80 and iq < 62: role = "a cutman, brave hands in other men's corners"
	elif marketability(b) >= 72: role = "a promoter, selling the next generation"
	elif int(b.personality.get("discipline", 50)) >= 75: role = "a judge, scorecard in hand"
	elif int(b.appeal) < 35: role = "a quiet life away from the sport"
	b.alumni_role = role
	add_footnote(b, "Retired and became %s." % role)
	if int(b.appeal) >= 55 or is_champion(b) or not (b.title_history as Dictionary).is_empty():
		add_news("🎓 %s will stay in boxing as %s." % [String(b.name), role])

func alumni_list() -> Array:
	var out: Array = []
	for b in boxers:
		if bool(b.retired) and String(b.get("alumni_role", "")) != "":
			out.append(b)
	out = _sorted_by_legacy(out)
	return out.slice(0, 15)

## Weekly v3.8 heartbeat: heat cools, call-outs form, requests arrive,
## promises are judged, credibility drifts home, eras roll.
func _v38_week() -> void:
	_fight_of_the_night()
	_promises_week()
	if week % 4 == 0:
		credibility = clampf(credibility + (50.0 - credibility) * 0.04, 0.0, 100.0)
		for b in boxers:
			if bool(b.retired): continue
			_ensure_v38(b)
			if abs_week() - int(b.get("last_fight_abs", -999)) > 20:
				b.heat = clampi(int(b.heat) - 2, 0, 100)
		# Persona-driven call-outs, stored with crowd interest.
		var made = 0
		for i in 40:
			if made >= 2: break
			var x: Dictionary = boxers[rng.randi() % boxers.size()]
			if bool(x.retired) or bool(x.mine): continue
			_ensure_v38(x)
			if String(x.persona) not in ["Aggressive", "Braggart", "Annoying", "Troll"]: continue
			var r = rankings(int(x.div) % 100, "", String(x.get("gender", "M")))
			if r.size() < 6: continue
			var y: Dictionary = r[rng.randi() % mini(10, r.size())]
			if int(y.id) == int(x.id) or bool(y.retired): continue
			var interest = callout_interest(x, y)
			if interest < 45: continue
			callouts.append({"id": next_request_id, "from_id": int(x.id), "to_id": int(y.id),
				"interest": interest, "abs": abs_week()})
			next_request_id += 1
			made += 1
			add_news("📣 CALL-OUT: %s %s (%s) calls out %s %s. Crowd interest %d/100.%s" % [
				flag_of(String(x.nation)), String(x.name), String(x.persona), flag_of(String(y.nation)), String(y.name), interest,
				" He is calling out YOUR man. Answer it from his page." if bool(y.mine) else ""])
		while callouts.size() > 14: callouts.pop_front()
		callouts = callouts.filter(func(c): return abs_week() - int(c.abs) <= 20)
	if week % 6 == 0:
		_make_fighter_request()
	if week == 1:
		_world_narrative()

## --- v3.8 record symmetry ----------------------------------------------
## Every bout lives on BOTH fighters' records. Live fights always wrote
## both rows; seeded histories invented opponents (or, in Real mode,
## borrowed a real name without writing his side), and a few edits
## (overturn reviews, library imports) only touched one side. Seeded
## rows are now paired between fighters in the world, live rows share
## a uid, and saves are repaired on load by adding missing mirrors.
## Invented seeded names that cannot be paired stay greyed (opp_id -1).

static func inverted_result(r: String) -> String:
	match r:
		"W": return "L"
		"L": return "W"
		_: return r

func _mirror_row(b: Dictionary, h: Dictionary, opp: Dictionary) -> Dictionary:
	var m = h.duplicate(true)
	m["opp_id"] = int(b.id); m["opp_name"] = String(b.name); m["opp_nation"] = String(b.nation)
	m["result"] = inverted_result(String(h.get("result", "")))
	m["opp_w"] = maxi(0, int(b.wins) - (1 if String(h.get("result", "")) == "W" else 0))
	m["opp_l"] = maxi(0, int(b.losses) - (1 if String(h.get("result", "")) == "L" else 0))
	m["opp_d"] = int(b.draws)
	m["weight_kg"] = float(h.get("opp_weight_kg", opp.get("weight_kg", 0.0)))
	m["opp_weight_kg"] = float(h.get("weight_kg", b.get("weight_kg", 0.0)))
	m["div"] = DIVISIONS[int(opp.div)]
	m["purse"] = int(h.get("purse", 0))
	# v3.8h: quality snapshot now describes b, the mirrored opponent.
	m["opp_ovr"] = overall(b)
	m["opp_champion"] = is_champion(b)
	m["opp_former_champion"] = bool(b.get("former_champion", false))
	m["opp_title_wins"] = _title_wins_of(b)
	m["opp_journeyman"] = is_generated_journeyman(b)
	return m

## Signature identifying one bout from either side, for mirror matching
## in saves written before uids existed.
func _row_signature(b: Dictionary, h: Dictionary) -> String:
	var uid = int(h.get("uid", 0))
	if uid > 0: return "u%d" % uid
	var lo = mini(int(b.id), int(h.get("opp_id", -1)))
	var hi = maxi(int(b.id), int(h.get("opp_id", -1)))
	var res_lo = String(h.get("result", "")) if int(b.id) == lo else inverted_result(String(h.get("result", "")))
	return "%d|%d|%d|%d|%s|%d|%s" % [lo, hi, int(h.get("year", 0)), int(h.get("week", 0)), String(h.get("method", "")), int(h.get("round", 0)), res_lo]

## Add any missing mirror rows. Totals (wins/losses) are NOT touched:
## they already counted the bout, only the record page was one-sided.
## Returns how many mirrors were added. Idempotent.
func repair_record_symmetry() -> int:
	_ensure_index()
	var counts: Dictionary = {} # signature -> {side_id: count, sample_b, sample_h}
	for b in boxers:
		for h in b.history:
			var oid = int(h.get("opp_id", -1))
			if oid <= 0 or oid == int(b.id): continue
			if by_id(oid).is_empty():
				h["opp_id"] = -1 # opponent left the world; name stays greyed
				continue
			var sig = _row_signature(b, h)
			if not counts.has(sig): counts[sig] = {"sides": {}, "rows": []}
			var sides: Dictionary = counts[sig]["sides"]
			sides[int(b.id)] = int(sides.get(int(b.id), 0)) + 1
			(counts[sig]["rows"] as Array).append([b, h])
	var added = 0
	for sig in counts.keys():
		var sides: Dictionary = counts[sig]["sides"]
		if sides.size() != 1: continue
		var pair: Array = (counts[sig]["rows"] as Array)[0]
		var b: Dictionary = pair[0]
		var h: Dictionary = pair[1]
		var opp = by_id(int(h.opp_id))
		if opp.is_empty(): continue
		for i in int(sides[int(b.id)]):
			opp.history.append(_mirror_row(b, h, opp))
			added += 1
		opp.history.sort_custom(func(x, y): return int(x.year) * 100 + int(x.week) < int(y.year) * 100 + int(y.week))
	return added

## Pair seeded W rows with seeded L rows (and D with D) between fighters
## of the same sex in neighbouring divisions, harmonising date, method
## and venue so both record pages tell the same story.
func _link_seeded_records() -> void:
	_ensure_index()
	# Bucket unmatched L/D rows by gender|div|year.
	var buckets: Dictionary = {}
	for b in boxers:
		for h in b.history:
			if int(h.get("opp_id", -1)) != -1: continue
			var r = String(h.get("result", ""))
			if r != "L" and r != "D": continue
			var key = "%s|%d|%d" % [String(b.get("gender", "M")), int(b.div), int(h.get("year", year))]
			if not buckets.has(key): buckets[key] = []
			buckets[key].append([b, h])
	var stoppage = ["KO", "TKO", "RTD"]
	for b in boxers:
		var h_idx = 0
		for h in b.history:
			h_idx += 1
			if int(h.get("opp_id", -1)) != -1: continue
			var r = String(h.get("result", ""))
			if r != "W" and r != "D": continue
			var want = "L" if r == "W" else "D"
			var best: Array = []
			var best_score = -999.0
			for dd in [-1, 0, 1]:
				for dy in range(-2, 3):
					var key = "%s|%d|%d" % [String(b.get("gender", "M")), int(b.div) + dd, int(h.get("year", year)) + dy]
					var bucket: Array = buckets.get(key, [])
					var checked = 0
					for cand in bucket:
						if checked >= 60: break
						var cb: Dictionary = cand[0]
						var ch: Dictionary = cand[1]
						if int(cb.id) == int(b.id): continue
						if int(ch.get("opp_id", -1)) != -1: continue
						if String(ch.get("result", "")) != want: continue
						checked += 1
						var score = 10.0 - absf(float(dy)) * 2.0 - absf(float(dd)) * 3.0
						var hm = String(h.get("method", ""))
						var cm = String(ch.get("method", ""))
						if (hm in stoppage) == (cm in stoppage): score += 3.0
						if hm == cm: score += 2.0
						# Early learning fights belong against club journeymen.
						if h_idx <= 8 and is_generated_journeyman(cb): score += 4.0
						if bool(b.get("real", false)) and bool(cb.get("real", false)): score += 2.0
						if score > best_score:
							best_score = score; best = cand
			if best.is_empty(): continue
			var opp: Dictionary = best[0]
			var oh: Dictionary = best[1]
			var uid = next_record_uid; next_record_uid += 1
			h["opp_id"] = int(opp.id); h["opp_name"] = String(opp.name); h["opp_nation"] = String(opp.nation)
			h["opp_w"] = maxi(0, int(opp.wins) - rng.randi_range(0, 6))
			h["opp_l"] = maxi(0, int(opp.losses) - rng.randi_range(0, 3))
			h["opp_d"] = int(opp.draws); h["uid"] = uid
			oh["opp_id"] = int(b.id); oh["opp_name"] = String(b.name); oh["opp_nation"] = String(b.nation)
			oh["opp_w"] = maxi(0, int(b.wins) - rng.randi_range(0, 6))
			oh["opp_l"] = maxi(0, int(b.losses) - rng.randi_range(0, 3))
			oh["opp_d"] = int(b.draws); oh["uid"] = uid
			# One bout, one story: the winner's row sets date/method/venue.
			oh["year"] = int(h.get("year", year)); oh["week"] = int(h.get("week", 1))
			oh["method"] = String(h.get("method", "")); oh["round"] = int(h.get("round", 0))
			oh["rounds_total"] = int(h.get("rounds_total", 8)); oh["venue"] = String(h.get("venue", ""))
			oh["title"] = bool(h.get("title", false))
	# Leftover rows on REAL fighters: borrow a real/club opponent and
	# write his mirror, dropping one of his unpaired invented rows of
	# the same result so his history length still matches his totals.
	if is_real_world():
		var pool_cache: Dictionary = {}
		for b in boxers:
			if not bool(b.get("real", false)): continue
			for h in b.history:
				if int(h.get("opp_id", -1)) != -1: continue
				var pkey = "%s|%d" % [String(b.get("gender", "M")), int(b.div)]
				if not pool_cache.has(pkey):
					var built: Array = []
					for x in boxers:
						if String(x.get("gender", "M")) != String(b.get("gender", "M")): continue
						if absi(int(x.div) - int(b.div)) > 1: continue
						if bool(x.get("real", false)) or is_generated_journeyman(x): built.append(x)
					pool_cache[pkey] = built
				var pool: Array = (pool_cache[pkey] as Array).filter(func(x): return int(x.id) != int(b.id))
				if pool.is_empty(): continue
				var opp2: Dictionary = pool[rng.randi() % pool.size()]
				var uid2 = next_record_uid; next_record_uid += 1
				h["opp_id"] = int(opp2.id); h["opp_name"] = String(opp2.name); h["opp_nation"] = String(opp2.nation)
				h["opp_w"] = maxi(0, int(opp2.wins) - rng.randi_range(0, 6))
				h["opp_l"] = maxi(0, int(opp2.losses) - rng.randi_range(0, 3))
				h["opp_d"] = int(opp2.draws); h["uid"] = uid2
				var mirror = _mirror_row(b, h, opp2)
				# Drop an unpaired invented row of the mirror's result.
				for i in range(opp2.history.size() - 1, -1, -1):
					var oh2: Dictionary = opp2.history[i]
					if int(oh2.get("opp_id", -1)) == -1 and String(oh2.get("result", "")) == String(mirror.result):
						opp2.history.remove_at(i)
						break
				opp2.history.append(mirror)
				opp2.history.sort_custom(func(x, y): return int(x.year) * 100 + int(x.week) < int(y.year) * 100 + int(y.week))

## Link a freshly imported fighter's seeded rows into this world.
func _link_imported_records(nb: Dictionary) -> void:
	for h in nb.history:
		h["uid"] = 0
		if int(h.get("opp_id", -1)) != -1:
			var hit = by_id(int(h.opp_id))
			if hit.is_empty() or String(hit.name) != String(h.get("opp_name", "")):
				h["opp_id"] = -1
	_link_seeded_records()
	repair_record_symmetry()


## --- v4.2 ranking reality ---------------------------------------------
## Zero BoxRec points is not a ranking. Unrated men are ordered by record
## evidence and rating below rated men, so a winless club fighter cannot
## sit at #1 in a thin division because the sort had nothing to separate.
func ranking_score(b: Dictionary, body: String = "") -> float:
	if boxrec_ratings():
		if is_rated(b):
			return 10000.0 + boxrec_points(b)
		return record_score(b) * 0.35 + float(overall(b)) * 0.45 \
			+ float(int(b.wins)) * 2.0 - float(int(b.losses)) * 3.0 \
			+ (25.0 if is_champion(b) else 0.0)
	if body != "" and is_world_belt(body):
		return float(b.body_points.get(body, b.points)) + float(overall(b)) * 0.05
	return float(b.points) + float(overall(b)) * 0.05 \
		+ float(int(b.wins)) * 0.2 - float(int(b.losses)) * 0.3

## Circuit level must be proven. A thin division does not make a 0-3
## club fighter a World-circuit Elite Contender.
func proven_circuit_cap(b: Dictionary) -> int:
	if is_champion(b): return 3
	if is_generated_journeyman(b): return 1
	var ovr = overall(b)
	if ovr >= 78 and int(b.wins) >= 10 and int(b.wins) > int(b.losses): return 3
	if ovr >= 68 and int(b.wins) >= 6 and int(b.wins) >= int(b.losses): return 2
	if ovr >= 58 or int(b.wins) >= 4: return 1
	return 0

func repair_circuit_levels() -> int:
	var changed = 0
	for b in boxers:
		if b.retired: continue
		var cap = proven_circuit_cap(b)
		if circuit_of(b) > cap:
			b.circuit = cap
			changed += 1
	return changed

func rankings(div: int, body: String = "", gender: String = "M") -> Array:
	if _rank_cache_week != abs_week():
		_rank_cache.clear(); _ovr_cache.clear(); _rank_of_cache.clear(); _rank_cache_week = abs_week()
	var ckey = "%d|%s|%s" % [div, body, gender]
	if _rank_cache.has(ckey): return (_rank_cache[ckey] as Array).duplicate()
	_ensure_index()
	var out: Array = []
	for b in _div_index.get(div, []):
		if b.div == div and not b.retired and String(b.get("gender", "M")) == gender: out.append(b)
	out.sort_custom(func(x, y): return ranking_score(x, body) > ranking_score(y, body))
	_rank_cache[ckey] = out.duplicate()
	for i in out.size():
		_rank_of_cache["%d|%s" % [int(out[i].id), body]] = i + 1
	return out

func rank_of(b: Dictionary, body: String = "") -> int:
	# Cached per week: matchmaking calls this hundreds of times, and
	# intra-week point moves do not need to reshuffle eligibility.
	if _rank_cache_week != abs_week():
		_rank_cache.clear(); _ovr_cache.clear(); _rank_of_cache.clear(); _rank_cache_week = abs_week()
	var rkey = "%d|%s" % [int(b.get("id", -1)), body]
	if _rank_of_cache.has(rkey): return int(_rank_of_cache[rkey])
	# Counting beats sorting.
	var mine_pts = ranking_score(b, body)
	var rank = 1
	_ensure_index()
	for o in _div_index.get(int(b.div), []):
		if o.div == b.div and not o.retired and o.id != b.id and String(o.get("gender", "M")) == String(b.get("gender", "M")):
			var pts = boxrec_points(o) if boxrec_ratings() else (float(o.body_points.get(body, o.points)) if body != "" and is_world_belt(body) else float(o.points))
			if boxrec_ratings() and is_rated(o) and not is_rated(b): rank += 1
			elif pts > mine_pts and not (boxrec_ratings() and is_rated(b) and not is_rated(o)): rank += 1
	_rank_of_cache[rkey] = rank
	return rank

func champion_of(div: int, belt: String) -> int:
	var v: Variant = champions.get(div, {})
	if typeof(v) != TYPE_DICTIONARY:
		return int(v) if belt == "WCB" else -1
	return int(v.get(belt, -1))

func champ_key(div: int, gender: String = "M") -> int:
	return div + 100 if gender == "F" else div

func sync_belt_list(b: Dictionary) -> void:
	# v3.1: scan only champion keys that exist (36), not all 118. A
	# superfight winner can end up holding a belt divisions from home.
	var out: Array = []
	for key in champions.keys():
		if typeof(champions[key]) != TYPE_DICTIONARY: continue
		for body in bodies() + (["RING"] if is_real_world() else []):
			if int(champions[key].get(body, -1)) == int(b.id) and not out.has(body): out.append(body)
	b.belts = out

func belts_of(b: Dictionary) -> Array:
	var out: Array = []
	for body in bodies() + (["RING"] if is_real_world() else []):
		if champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), body) == int(b.id): out.append(body)
	return out

func major_belts_of(b: Dictionary) -> Array:
	var out: Array = []
	for body in bodies():
		if champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), body) == int(b.id): out.append(body)
	return out

## Every title a man holds, as [division, belt] pairs. A cross-division
## superfight winner holds a belt outside his own division, so retirement,
## drug strips and champion checks must look across all divisions, not
## only b.div. Looking only at b.div left a retired man holding the WBX
## belt in the neighbouring division (the v1.9h test failure).
func held_titles(b: Dictionary) -> Array:
	var out: Array = []
	for d in DIVISIONS.size():
		for belt in all_belt_names(d):
			if champion_of(champ_key(d, String(b.get("gender", "M"))), belt) == int(b.id):
				out.append([champ_key(d, String(b.get("gender", "M"))), belt])
	return out

func is_champion(b: Dictionary) -> bool:
	# Fast path via the maintained belt list; held_titles() full scan is
	# kept for rare strip/retirement paths only.
	for belt in b.get("belts", []):
		if is_world_belt(String(belt)) or String(belt) == "RING": return true
	for dd in [int(b.div) - 1, int(b.div), int(b.div) + 1]:
		if dd < 0 or dd >= DIVISIONS.size(): continue
		for body in bodies() + (["RING"] if is_real_world() else []):
			if champion_of(champ_key(dd, String(b.get("gender", "M"))), body) == int(b.id): return true
	return false

func is_undisputed(b: Dictionary) -> bool:
	return major_belts_of(b).size() == bodies().size() and bodies().size() >= 2

func all_belt_names(div: int) -> Array:
	var out: Array = bodies() + (["RING"] if is_real_world() else []) + REGIONAL_BELTS.duplicate()
	for cb in custom_belts:
		if int(cb.get("div", -1)) == -1 or int(cb.get("div", -1)) == div:
			out.append(String(cb.name))
	return out

func is_custom_belt(belt: String) -> bool:
	for cb in custom_belts:
		if String(cb.name) == belt: return true
	return false

func stakes_for(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	for belt in all_belt_names(int(a.div)):
		var holder = champion_of(champ_key(int(a.div), String(a.get("gender", "M"))), belt)
		if holder == int(a.id) or holder == int(b.id):
			out.append(belt)
	# Circuit title: same region, same division, one man holds the local crown.
	if int(a.div) == int(b.div) and String(a.get("region", "")) == String(b.get("region", "")) \
			and mini(circuit_of(a), circuit_of(b)) <= 1:
		var rc = regional_champion(int(a.div), String(a.get("region", "")))
		if not rc.is_empty() and (int(rc.id) == int(a.id) or int(rc.id) == int(b.id)):
			out.append("%s Title" % (belt_label("Regional", a) if is_real_world() else String(a.get("region", "Regional"))))
	return out

func _record_title(b: Dictionary, belt: String, div: int) -> void:
	var key = "%s %s" % [belt, DIVISIONS[div % 100]]
	if not b.title_history.has(key):
		b.title_history[key] = {"times": 0, "defences": 0}
	b.title_history[key]["times"] = int(b.title_history[key]["times"]) + 1

func _award_belt(b: Dictionary, belt: String, div: int, seeded: bool = false) -> void:
	if is_world_belt(belt) or belt == "RING":
		if not champions.has(div) or typeof(champions[div]) != TYPE_DICTIONARY: champions[div] = {}
		champions[div][belt] = b.id
		if not b.belts.has(belt): b.belts.append(belt)
	elif is_custom_belt(belt):
		if not champions.has(div) or typeof(champions[div]) != TYPE_DICTIONARY: champions[div] = {}
		champions[div][belt] = b.id
		if not b.custom_belts.has(belt): b.custom_belts.append(belt)
	else:
		if not champions.has(div) or typeof(champions[div]) != TYPE_DICTIONARY: champions[div] = {}
		champions[div][belt] = b.id
		if not b.regional_belts.has(belt): b.regional_belts.append(belt)
	_record_title(b, belt, div)
	sync_belt_list(b)
	if int(b.age) > int(oldest_champion.get("age", 0)) and is_world_belt(belt):
		oldest_champion = {"name": b.name, "age": int(b.age), "div": DIVISIONS[div % 100]}
	if is_undisputed(b) and not b.undisputed_divs.has(DIVISIONS[div % 100]):
		b.undisputed_divs.append(DIVISIONS[div % 100])
		b.legacy_bonus = float(b.legacy_bonus) + 60.0
		if not seeded:
			add_news("👑 %s is UNDISPUTED %s champion, holding every major belt (%s)!" % [b.name, DIVISIONS[div % 100], belt_labels(bodies(), b)])
	# v3.1h: a world champion does not sit on Regional/Intercontinental
	# belts. Winning (or being awarded) a world belt vacates them at once.
	if (is_world_belt(belt) or belt == "RING") and not seeded:
		_vacate_minor_belts(b, "he is a world champion now")

func _remove_belt(b: Dictionary, belt: String, div: int) -> void:
	if champion_of(div, belt) == int(b.id):
		champions[div].erase(belt)
	sync_belt_list(b)
	b.regional_belts.erase(belt)
	b.custom_belts.erase(belt)

func _set_mandatory(div: int, body: String) -> void:
	var holder = champion_of(div, body)
	for cand in rankings(div, body):
		if cand.id != holder and int(cand.banned_weeks) == 0 and not cand.retired and not is_generated_journeyman(cand):
			mandatories["%d:%s" % [div, body]] = cand.id
			return

func mandatory_for(div: int, body: String) -> int:
	return int(mandatories.get("%d:%s" % [div, body], -1))

func accolades_of(b: Dictionary) -> Array:
	var out: Array = []
	for key in b.title_history.keys():
		var th: Dictionary = b.title_history[key]
		var parts = String(key).split(" ", false, 1)
		var shown = belt_label(parts[0], b) + " " + (parts[1] if parts.size() > 1 else "")
		out.append("%d time %s Champion (%d defences)" % [int(th.times), shown, int(th.defences)])
	for acc in b.accolades:
		out.append(String(acc))
	for div_name in b.undisputed_divs:
		out.append("Undisputed World Champion at %s" % div_name)
	return out

## --- v3.8h GOAT / legacy scoring: quality over quantity --------------
## Long's rule: anyone with a larger record can be GOAT, but quality is
## what counts. A 30-0 man who beat the best outranks a 70-win man who
## farmed journeymen. Wins are priced by who was beaten (rating and
## belt status on fight night when snapshotted, current state for old
## rows, record-only estimate for invented seeded names), sorted best
## first with diminishing returns, so piling up club wins adds almost
## nothing. Titles, undisputed reigns, divisions conquered and
## defences carry real weight; longevity and raw wins are secondary
## and capped; losses to journeymen hurt far more than losses to elite.

func _title_wins_of(b: Dictionary) -> int:
	var n = 0
	for key in b.get("title_history", {}).keys():
		n += int(b.title_history[key].get("times", 0))
	return n

## 0-100: how good the opponent in this record row was.
func _opp_quality_at(h: Dictionary) -> float:
	var ow = int(h.get("opp_w", 0)); var ol = int(h.get("opp_l", 0)); var od = int(h.get("opp_d", 0))
	var fights = ow + ol + od
	var win_pct = float(ow) / float(maxi(1, fights))
	# Record quality: proven winners score, padded records are capped
	# by the rating term below; a losing record cannot look elite.
	var rec_q = clampf(38.0 + win_pct * 42.0 + minf(float(ow), 30.0) * 0.45 - float(ol) * 0.8, 15.0, 92.0)
	var ovr = int(h.get("opp_ovr", 0))
	if ovr <= 0:
		var oid = int(h.get("opp_id", -1))
		if oid > 0:
			var opp = by_id(oid)
			if not opp.is_empty(): ovr = overall(opp)
	var q: float
	if ovr > 0:
		q = float(ovr) * 0.68 + rec_q * 0.32
	else:
		# Invented seeded name: record only, hard-capped below elite.
		q = minf(rec_q * 0.85, 72.0)
	if bool(h.get("opp_journeyman", false)): q = minf(q, 55.0)
	# Seeded rows (no fight-night snapshot, no purse/scores/referee) were
	# paired with a plausible opponent after the fact, so their quality
	# is an estimate, never proven elite. Cap below the elite band so
	# invented seeded wins cannot outrank real ones fought in-career.
	if ovr > 0 and int(h.get("opp_ovr", 0)) <= 0 \
			and int(h.get("purse", 0)) <= 0 and String(h.get("scores", "")) == "" \
			and String(h.get("referee", "")) == "":
		q = minf(q, 76.0)
	if bool(h.get("opp_champion", false)): q += 7.0
	elif int(h.get("opp_title_wins", 0)) > 0 or bool(h.get("opp_former_champion", false)): q += 3.5
	elif bool(h.get("title", false)): q += 2.0
	return clampf(q, 10.0, 99.0)

## What one win is worth before diminishing returns. Elite wins pay
## roughly twenty times a journeyman win.
static func _win_value(q: float) -> float:
	if q >= 90.0: return 46.0
	if q >= 85.0: return 36.0
	if q >= 80.0: return 27.0
	if q >= 75.0: return 19.0
	if q >= 70.0: return 13.0
	if q >= 65.0: return 8.5
	if q >= 60.0: return 5.0
	if q >= 55.0: return 3.0
	return 1.6

func goat_breakdown(b: Dictionary) -> Dictionary:
	var win_vals: Array = [] # [value, quality, opp_name, opp_key]
	var champion_wins = 0
	var elite_wins = 0
	var champion_opps: Dictionary = {} # unique reigning champions beaten
	var elite_opps: Dictionary = {} # unique elite opponents beaten
	var draw_counts: Dictionary = {}
	var draw_pts = 0.0
	var loss_penalty = 0.0
	var quality_losses = 0
	for h in b.get("history", []):
		if bool(h.get("exhibition", false)): continue
		var res = String(h.get("result", ""))
		var q = _opp_quality_at(h)
		var opp_key = str(int(h.get("opp_id", -1))) if int(h.get("opp_id", -1)) > 0 else String(h.get("opp_name", ""))
		if res == "W":
			var v = _win_value(q)
			if String(h.get("method", "")) in ["KO", "TKO", "RTD"] and q >= 70.0:
				v *= 1.15 # stopping a quality man counts extra
			win_vals.append([v, q, String(h.get("opp_name", "")), opp_key])
			if bool(h.get("opp_champion", false)):
				champion_wins += 1
				champion_opps[opp_key] = true
			if q >= 80.0:
				elite_wins += 1
				elite_opps[opp_key] = true
		elif res == "D":
			# Repeat draws with the same man fade like repeat wins.
			var dn = int(draw_counts.get(opp_key, 0))
			draw_counts[opp_key] = dn + 1
			draw_pts += _win_value(q) * 0.35 * (1.0 if dn == 0 else (0.4 if dn == 1 else 0.15))
		elif res == "L":
			# Losing to the best is cheap; losing to a club man is not.
			loss_penalty += clampf((78.0 - q) * 0.55, 2.0, 26.0)
			if q >= 80.0: quality_losses += 1
	win_vals.sort_custom(func(x, y): return float(x[0]) > float(y[0]))
	var quality_pts = 0.0
	var win_counts: Dictionary = {}
	for i in win_vals.size():
		# Best wins count in full; each further win counts a little
		# less, so volume alone can never catch quality.
		# Beating the same man again is a rivalry settled, not a new
		# scalp: the rematch win pays 40 percent, further wins 15.
		var key = String(win_vals[i][3])
		var n = int(win_counts.get(key, 0))
		win_counts[key] = n + 1
		var rivalry_factor = 1.0 if n == 0 else (0.4 if n == 1 else 0.15)
		quality_pts += float(win_vals[i][0]) * rivalry_factor * pow(0.986, float(i))
	loss_penalty = minf(loss_penalty, 160.0)
	# Titles: world belts and divisions conquered, defences, undisputed.
	var defences = 0
	var world_title_times = 0
	var title_divs: Dictionary = {}
	for key in b.get("title_history", {}).keys():
		var parts = String(key).split(" ", false, 1)
		var belt = parts[0]
		var dname = parts[1] if parts.size() > 1 else ""
		defences += int(b.title_history[key].get("defences", 0))
		if is_world_belt(belt) or belt == "RING":
			world_title_times += int(b.title_history[key].get("times", 0))
			if dname != "": title_divs[dname] = true
	var undisputed_n = (b.get("undisputed_divs", []) as Array).size()
	var raw_title_pts = float(world_title_times) * 14.0 \
		+ float(maxi(0, title_divs.size() - 1)) * 45.0 \
		+ float(undisputed_n) * 55.0 \
		+ minf(float(defences), 25.0) * 5.0
	# Belts won early in a thin division are promise, not all-time proof.
	# Title legacy scales with the quality actually beaten.
	var title_quality_factor = clampf((quality_pts + float(elite_opps.size()) * 20.0 + float(champion_opps.size()) * 25.0) / 220.0, 0.15, 1.0)
	var title_pts = raw_title_pts * title_quality_factor
	# Undefeated only impresses against quality opposition.
	var unbeaten_pts = 0.0
	if int(b.losses) == 0 and int(b.wins) >= 12:
		unbeaten_pts = minf(30.0 + float(elite_opps.size()) * 9.0 + float(champion_opps.size()) * 7.0, 150.0)
	# Longevity and raw volume: real, secondary, capped hard.
	var fights = int(b.wins) + int(b.losses) + int(b.draws)
	var longevity_pts = minf(float(fights), 60.0) * 0.8 + minf(float(int(b.wins)), 50.0) * 0.5
	var ko_pts = minf(float(int(b.kos)), 40.0) * 0.7
	# Earnings stay out of legacy. Purses track appeal, heat and
	# marketability, so money would pay a popular man up to 40
	# GOAT points, nearly a full elite win, for selling tickets.
	var honours_pts = float(int(b.get("awards", 0))) * 18.0 \
		+ float(int(b.get("tournament_wins", 0))) * 25.0 \
		+ float(b.get("legacy_bonus", 0.0))
	var total = quality_pts + draw_pts - loss_penalty + title_pts \
		+ unbeaten_pts + longevity_pts + ko_pts + honours_pts
	# Career maturity: a 5-0 or 12-0 champion has not built a GOAT case
	# yet, however shiny the belts are. By 25 fights the case is real.
	var maturity = 1.0
	if fights < 15: maturity = 0.45 + float(fights) * 0.03
	elif fights < 25: maturity = 0.90
	total *= maturity
	var best: Array = []
	for i in win_vals.size():
		if best.size() >= 3: break
		if float(win_vals[i][1]) >= 70.0 and not best.has(String(win_vals[i][2])):
			best.append(String(win_vals[i][2]))
	var reasons: Array = []
	if champion_wins > 0: reasons.append("%d win%s over reigning champions" % [champion_wins, "s" if champion_wins != 1 else ""])
	if elite_wins > 0: reasons.append("%d elite win%s (80+ opposition)" % [elite_wins, "s" if elite_wins != 1 else ""])
	if undisputed_n > 0: reasons.append("undisputed in %d division%s" % [undisputed_n, "s" if undisputed_n != 1 else ""])
	elif title_divs.size() > 1: reasons.append("world champion in %d divisions" % title_divs.size())
	elif world_title_times > 0: reasons.append("%d world title win%s" % [world_title_times, "s" if world_title_times != 1 else ""])
	if defences > 0: reasons.append("%d title defence%s" % [defences, "s" if defences != 1 else ""])
	if int(b.losses) == 0 and int(b.wins) >= 12: reasons.append("undefeated %d-0" % int(b.wins))
	if not best.is_empty(): reasons.append("best wins: " + ", ".join(best))
	if reasons.is_empty(): reasons.append("built on volume, few quality wins")
	return {"total": total, "quality": quality_pts, "titles": title_pts,
		"unbeaten": unbeaten_pts, "longevity": longevity_pts + ko_pts,
		"honours": honours_pts, "loss_penalty": loss_penalty,
		"champion_wins": champion_wins, "elite_wins": elite_wins,
		"quality_losses": quality_losses, "defences": defences,
		"title_divs": title_divs.size(), "undisputed": undisputed_n,
		"best_wins": best, "reasons": reasons}

func legacy_score(b: Dictionary) -> float:
	return float(goat_breakdown(b).total)

func _sorted_by_legacy(list: Array) -> Array:
	var scores: Dictionary = {}
	for b in list: scores[int(b.id)] = legacy_score(b)
	var out = list.duplicate()
	out.sort_custom(func(x, y): return float(scores[int(x.id)]) > float(scores[int(y.id)]))
	return out

func hall_of_fame() -> Array:
	var out: Array = []
	for b in boxers:
		if b.retired: out.append(b)
	return _sorted_by_legacy(out)

func goat_ranking() -> Array:
	return _sorted_by_legacy(boxers)

func legacy_records() -> Dictionary:
	var rec = {"most_wins": {}, "most_kos": {}, "most_fights": {}, "most_earnings": {}}
	for b in boxers:
		if rec.most_wins.is_empty() or int(b.wins) > int(rec.most_wins.wins): rec.most_wins = b
		if rec.most_kos.is_empty() or int(b.kos) > int(rec.most_kos.kos): rec.most_kos = b
		var fights = int(b.wins) + int(b.losses) + int(b.draws) + int(b.ncs)
		var rf = 0
		if not rec.most_fights.is_empty():
			rf = int(rec.most_fights.wins) + int(rec.most_fights.losses) + int(rec.most_fights.draws) + int(rec.most_fights.ncs)
		if rec.most_fights.is_empty() or fights > rf: rec.most_fights = b
		if rec.most_earnings.is_empty() or int(b.earnings) > int(rec.most_earnings.earnings): rec.most_earnings = b
	rec["oldest_champion"] = oldest_champion
	return rec

func signing_fee(b: Dictionary) -> int:
	var r = rank_of(b)
	var fee = int(1500 + max(0, 45 - r) * 900 + overall(b) * 110)
	if is_champion(b): fee = int(fee * 2.2)
	if int(b.get("promoter_id", -1)) != -1:
		fee = int(fee * 1.8) # buy him out of a promoter contract
	elif is_free_agent(b):
		fee = int(fee * 0.7) # free agent: no buyout, just his signature
	return fee

## Sign a man to the player's stable. Free agents of any ranking can sign;
## promoter men cost the buyout in signing_fee.
func sign_boxer(b: Dictionary) -> bool:
	if b.is_empty() or bool(b.get("mine", false)) or bool(b.get("retired", false)): return false
	var fee = signing_fee(b)
	if money < fee: return false
	money -= fee
	var old_promoter = promoter_of(b)
	if not old_promoter.is_empty():
		(old_promoter.stable as Array).erase(b.id)
		add_news("🎩 %s buys %s %s out of his %s contract for %s." % [gym_name, flag_of(b.nation), b.name, String(old_promoter.get("company", old_promoter.name)), money_text(fee)])
	b.mine = true
	b.promoter_id = -1
	b.contract_weeks = 104
	b.free_agent_since = -1
	apply_start_level(b)
	add_news("✍️ %s signs %s %s (%s) for %s. Two-year contract." % [gym_name, flag_of(b.nation), b.name, DIVISIONS[int(b.div)], money_text(fee)])
	return true

func money_text(n: int) -> String:
	return "£" + str(n)

## Release a man from a promoter (or the player) into free agency.
func release_to_free_agency(b: Dictionary, reason: String = "") -> void:
	var pr = promoter_of(b)
	if not pr.is_empty(): (pr.stable as Array).erase(b.id)
	b.promoter_id = -1
	b.mine = false
	b.contract_weeks = 0
	b.free_agent_since = abs_week()
	if overall(b) >= 68 or is_champion(b) or bool(b.get("real", false)):
		add_news("🆓 FREE AGENT: %s %s (%s, #%d, %d-%d-%d) is on the market%s. Anyone can sign him." % [
			flag_of(b.nation), b.name, DIVISIONS[int(b.div)], rank_of(b), b.wins, b.losses, b.draws,
			" — " + reason if reason != "" else ""])

func opinion_of(b: Dictionary, opp_id: int) -> int:
	return int(b.opinions.get(str(opp_id), 0))

func set_opinion(b: Dictionary, opp_id: int, val: int) -> void:
	b.opinions[str(opp_id)] = clampi(val, -2, 2)

func purse_for(a: Dictionary, b: Dictionary) -> int:
	var top = mini(rank_of(a), rank_of(b))
	var base = 2500 + max(0, 42 - top) * 1400
	var stakes = stakes_for(a, b)
	if stakes.size() >= 4: base *= 6
	elif stakes.size() >= 2: base *= 4
	elif stakes.size() == 1 and is_world_belt(stakes[0]): base *= 3
	elif stakes.size() == 1: base = int(base * 1.6)
	# grudge rematches and brother-vs-brother sell
	var op = opinion_of(a, b.id)
	if op <= -1: base = int(base * 1.35)
	if int(a.brother_id) == b.id: base = int(base * 1.6)
	if is_undefeated(a) and is_undefeated(b) and int(a.wins) >= 8 and int(b.wins) >= 8:
		base = int(base * 1.8) # somebody's 0 has got to go
	elif is_undefeated(a) or is_undefeated(b):
		base = int(base * 1.2)
	base = int(base * (0.8 + float(a.appeal + b.appeal) / 500.0))
	base = int(base * era_purse_mult() * (0.85 + float(marketability(a) + marketability(b)) / 650.0) * (0.9 + float(int(a.get("heat", 30)) + int(b.get("heat", 30))) / 600.0))
	if is_elite_amateur(a) or is_elite_amateur(b): base = int(base * 1.35)
	base = int(base * (1.0 + float(int(a.get("hype", 0)) + int(b.get("hype", 0))) / 220.0))
	if is_bare_knuckle(): base = int(base * 0.85) # smaller purses, bigger spectacle
	if mini(circuit_of(a), circuit_of(b)) == 0 and not stakes.any(func(z): return is_world_belt(z)):
		base = int(base * 0.35) # local hall money on the regional circuit
	elif mini(circuit_of(a), circuit_of(b)) == 1 and not stakes.any(func(z): return is_world_belt(z)):
		base = int(base * 0.6)
	return base

func brothers_refuse(a: Dictionary, b: Dictionary) -> bool:
	if int(a.brother_id) != b.id: return false
	var la = int(a.personality.loyalty)
	var lb = int(b.personality.loyalty)
	# loyal brothers refuse; a hot-tempered, low-loyalty pair will fight for money
	return la + lb >= 110

func available(b: Dictionary) -> bool:
	return not b.retired and int(b.injured_weeks) == 0 and int(b.rest_weeks) == 0 and int(b.banned_weeks) == 0 and int(b.get("unavailable_weeks", 0)) == 0 and int(b.get("booked_bout", -1)) == -1

func abs_week() -> int:
	return year * 52 + week

## --- v3.3 calendar dates -------------------------------------------------
## The sim still ticks in weeks internally, but every date the player sees
## is a real calendar date: week 1 starts 1 Jan, each tick adds seven days.
const MONTH_NAMES := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const MONTH_FULL := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
const MONTH_DAYS := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

static func date_parts(y: int, w: int) -> Array: # [year, month 1-12, day]
	var leap = (y % 4 == 0 and y % 100 != 0) or y % 400 == 0
	var doy = clampi((w - 1) * 7 + 1, 1, 366 if leap else 365)
	var m = 0
	while m < 11:
		var dim = MONTH_DAYS[m] + (1 if m == 1 and leap else 0)
		if doy <= dim: break
		doy -= dim; m += 1
	return [y, m + 1, doy]

static func fmt_date(y: int, w: int) -> String: # 25 Feb 1995
	var d = date_parts(y, w)
	return "%d %s %d" % [int(d[2]), MONTH_NAMES[int(d[1]) - 1], int(d[0])]

static func fmt_date_iso(y: int, w: int) -> String: # 1995-02-25, BoxRec style
	var d = date_parts(y, w)
	return "%04d-%02d-%02d" % [int(d[0]), int(d[1]), int(d[2])]

static func fmt_month_year(y: int, w: int) -> String: # February 1995
	var d = date_parts(y, w)
	return "%s %d" % [MONTH_FULL[int(d[1]) - 1], int(d[0])]

func fmt_date_abs(abs_w: int) -> String:
	var y = (abs_w - 1) / 52
	return fmt_date(y, abs_w - y * 52)

func today_text() -> String: return fmt_date(year, week)
func month_year_text() -> String: return fmt_month_year(year, week)

## --- v3.3 round progression + early-career matchmaking ------------------
## 4-6 rounds learning the trade, then 8, then 10, then 12 for
## title/elite level. Elite amateurs step up sooner, never straight to 12.
func progression_rounds(b: Dictionary) -> int:
	var fights = total_fights(b)
	var eff = fights + (5 if is_elite_amateur(b) else (2 if int(b.get("pedigree", 0)) >= 70 else 0))
	if is_champion(b): return 12
	if eff < 3: return 4
	if eff < 7: return 6
	if eff < 12: return 8
	if eff < 18 and rank_of(b) > 12: return 10
	return 12 if rank_of(b) <= 12 else 10

func is_journeyman(b: Dictionary) -> bool:
	var fights = total_fights(b)
	if fights < 6: return false
	return int(b.losses) >= int(b.wins) or (boxer_stars(b) == 0 and int(b.wins) <= int(b.losses) + 3)

func early_career(b: Dictionary) -> bool:
	return total_fights(b) < 8 and not is_elite_amateur(b)

## A suitable early opponent: a journeyman, or a fellow novice learning
## the trade. Established winning records are for later.
func early_opponent_ok(prospect: Dictionary, opp: Dictionary) -> bool:
	if not early_career(prospect): return true
	if is_journeyman(opp): return true
	if total_fights(opp) < 8: return true
	return int(opp.wins) <= int(opp.losses) + 2

const NATION_CITIES := {
	"Greek": ["Athens", "Thessaloniki", "Patras", "Heraklion", "Larissa"],
	"Albanian": ["Tirana", "Durres", "Shkoder", "Vlore"],
	"Turkish": ["Istanbul", "Ankara", "Izmir"],
	"British": ["London", "Manchester", "Liverpool", "Glasgow", "Cardiff", "Sheffield"],
	"Irish": ["Dublin", "Belfast", "Cork"],
	"German": ["Berlin", "Hamburg", "Munich", "Cologne"],
	"French": ["Paris", "Marseille", "Lyon"],
	"Italian": ["Rome", "Milan", "Naples", "Turin"],
	"Spanish": ["Madrid", "Barcelona", "Valencia"],
	"Ukrainian": ["Kyiv", "Lviv", "Odesa", "Kharkiv"],
	"Russian": ["Moscow", "St Petersburg", "Kazan", "Chelyabinsk"],
	"Polish": ["Warsaw", "Krakow", "Lodz", "Gdansk"],
	"American": ["Las Vegas", "New York", "Los Angeles", "Chicago", "Detroit", "Philadelphia", "Houston"],
	"Canadian": ["Toronto", "Montreal", "Vancouver"],
	"Mexican": ["Mexico City", "Guadalajara", "Tijuana", "Monterrey"],
	"Cuban": ["Havana", "Santiago de Cuba"],
	"Brazilian": ["Sao Paulo", "Rio de Janeiro"],
	"Argentine": ["Buenos Aires", "Cordoba"],
	"Panamanian": ["Panama City", "Colon"],
	"Puerto Rican": ["San Juan", "Caguas"],
	"Jamaican": ["Kingston"],
	"Venezuelan": ["Caracas", "Maracaibo"],
	"Dominican": ["Santo Domingo"],
	"Colombian": ["Bogota", "Barranquilla"],
	"Nicaraguan": ["Managua"],
	"Nigerian": ["Lagos", "Ibadan"],
	"Ghanaian": ["Accra", "Kumasi"],
	"Egyptian": ["Cairo", "Alexandria"],
	"South African": ["Johannesburg", "Cape Town", "Durban"],
	"Angolan": ["Luanda"],
	"Congolese": ["Kinshasa"],
	"Kazakh": ["Almaty", "Astana"],
	"Uzbek": ["Tashkent"],
	"Indian": ["Delhi", "Mumbai"],
	"Pakistani": ["Karachi", "Lahore"],
	"Japanese": ["Tokyo", "Osaka", "Nagoya"],
	"South Korean": ["Seoul", "Busan"],
	"Filipino": ["Manila", "Cebu City", "Davao"],
	"Thai": ["Bangkok"],
	"Indonesian": ["Jakarta"],
	"Australian": ["Sydney", "Melbourne", "Brisbane", "Perth"],
}

func city_for(nation: String) -> String:
	var cities: Array = NATION_CITIES.get(nation, [])
	if cities.is_empty(): return ""
	return String(cities[rng.randi() % cities.size()])

## BoxRec-style profile fields for the boxer page.
func profile_of(b: Dictionary) -> Dictionary:
	var bouts = total_fights(b)
	var rounds_boxed = 0
	var first_y = 0; var first_w = 1; var last_y = 0
	for h in b.history:
		rounds_boxed += int(h.get("round", 0))
		var hy = int(h.get("year", 0))
		if hy > 0 and (first_y == 0 or hy < first_y or (hy == first_y and int(h.get("week", 1)) < first_w)):
			first_y = hy; first_w = int(h.get("week", 1))
		last_y = maxi(last_y, hy)
	if bouts > b.history.size(): # seeded history is a sample of a long career
		rounds_boxed = int(round(float(rounds_boxed) * float(bouts) / float(maxi(1, b.history.size()))))
	var debut_y = int(b.get("debut_year", 0))
	if debut_y <= 0: debut_y = first_y
	var ko_pct = 0.0
	if int(b.wins) > 0: ko_pct = 100.0 * float(b.kos) / float(b.wins)
	var ko_losses = 0
	for h in b.history:
		if String(h.get("result", "")) == "L" and String(h.get("method", "")) in ["KO", "TKO", "RTD"]: ko_losses += 1
	return {"alias": String(b.get("nick", "")), "division": DIVISIONS[int(b.div)],
		"status": "inactive" if b.retired else "active", "bouts": bouts,
		"rounds_boxed": rounds_boxed, "ko_pct": ko_pct, "ko_losses": ko_losses,
		"career": ("%d-%d" % [debut_y, last_y if b.retired and last_y > 0 else year]) if debut_y > 0 else "yet to debut",
		"debut": fmt_date(debut_y, first_w) if debut_y > 0 and bouts > 0 else "yet to debut",
		"sex": "female" if String(b.get("gender", "M")) == "F" else "male",
		"nationality": String(b.nation), "stance": String(b.stance).to_lower(),
		"height_cm": float(b.height_cm), "reach_cm": float(b.reach_cm),
		"residence": String(b.get("residence", "")), "birthplace": String(b.get("birthplace", ""))}

## Last-six form dots for a record row: results before that bout,
## oldest to newest, W/L/D/NC letters the UI colours.
func form_before(b: Dictionary, hist_index_from_end: int) -> Array:
	var hist: Array = b.history
	var idx = hist.size() - 1 - hist_index_from_end
	var out: Array = []
	for i in range(maxi(0, idx - 6), idx):
		out.append(String(hist[i].get("result", "")))
	return out

func is_undefeated(b: Dictionary) -> bool:
	return int(b.losses) == 0 and int(b.wins) > 0

func total_fights(b: Dictionary) -> int:
	return int(b.wins) + int(b.losses) + int(b.draws) + int(b.ncs)

func tier_of(b: Dictionary) -> String:
	if is_generated_journeyman(b): return "Club Journeyman"
	if is_undisputed(b): return "Undisputed Champion"
	if is_champion(b): return "World Champion"
	if not b.regional_belts.is_empty() or not b.custom_belts.is_empty(): return "Title Holder"
	var r = rank_of(b)
	var ovr = overall(b)
	if int(b.losses) > int(b.wins): return "Journeyman"
	if r <= 5 and ovr >= 78 and int(b.wins) >= 10: return "Elite Contender"
	if r <= 15 and ovr >= 70 and int(b.wins) >= 8: return "Contender"
	if ovr >= 66 and int(b.wins) >= 6: return "Gatekeeper"
	if int(b.age) <= 24 and int(b.losses) <= 2 and (int(b.wins) >= 3 or int(b.get("pedigree", 0)) >= 70): return "Prospect"
	if ovr >= 58 or int(b.wins) >= 4: return "Club Fighter"
	return "Journeyman"

func booked_bout_of(b: Dictionary) -> Dictionary:
	if int(b.get("booked_bout", -1)) == -1: return {}
	for bout in booked_bouts:
		if int(bout.id) == int(b.get("booked_bout", -1)): return bout
	return {}

func unavailable_reason(b: Dictionary, weeks_ahead: int = 0) -> String:
	if b.retired: return "Retired"
	if int(b.banned_weeks) > weeks_ahead: return "🚫 Drug ban, %d wks left" % int(b.banned_weeks)
	if int(b.get("unavailable_weeks", 0)) > weeks_ahead: return "⚖️ Unavailable (outside life), %d wks" % int(b.unavailable_weeks)
	if int(b.injured_weeks) > weeks_ahead: return "🤕 Injured, %d wks out" % int(b.injured_weeks)
	var bout = booked_bout_of(b)
	if not bout.is_empty():
		var opp = by_id(int(bout.b) if int(bout.a) == int(b.id) else int(bout.a))
		var when = int(bout.week_abs) - abs_week()
		return "📅 Booked vs %s in %d wk%s" % [opp.name if not opp.is_empty() else "TBA", maxi(0, when), "s" if when != 1 else ""]
	if int(b.rest_weeks) > weeks_ahead: return "😴 In camp/recovery, %d wks" % int(b.rest_weeks)
	return ""

## Hierarchy: who may challenge whom. Returns ok/reason/rounds/kind/stakes.
func challenge_check(a: Dictionary, b: Dictionary, superfight: bool = false, weeks_ahead: int = 0) -> Dictionary:
	if String(a.get("gender", "M")) != String(b.get("gender", "M")):
		return {"ok": false, "reason": "Men and women box in their own divisions.", "rounds": 0, "kind": "", "stakes": []}
	var stakes = stakes_for(a, b) if int(a.div) == int(b.div) else []
	if superfight and int(a.div) != int(b.div):
		# The champion's belts in his division are on the line.
		var champ_side = b if is_champion(b) else a
		for belt in all_belt_names(int(champ_side.div)):
			if champion_of(champ_key(int(champ_side.div), String(champ_side.get("gender", "M"))), belt) == int(champ_side.id): stakes.append(belt)
	if int(a.div) != int(b.div) and not superfight:
		return {"ok": false, "reason": "Different divisions. Only a promoter superfight can cross weights.", "rounds": 0, "kind": "", "stakes": stakes}
	if brothers_refuse(a, b):
		return {"ok": false, "reason": "👬 The brothers refuse to fight each other.", "rounds": 0, "kind": "", "stakes": stakes}
	for x in [a, b]:
		var why = unavailable_reason(x, weeks_ahead)
		if why != "":
			return {"ok": false, "reason": "%s is unavailable: %s" % [x.name, why], "rounds": 0, "kind": "", "stakes": stakes}
	var ra = rank_of(a); var rb = rank_of(b)
	var learning_fight = (is_generated_journeyman(a) and (early_career(b) or bool(b.get("comeback_pending", false)))) or (is_generated_journeyman(b) and (early_career(a) or bool(a.get("comeback_pending", false))))
	if not superfight and not learning_fight and (not circuit_allows(a, b) or not circuit_allows(b, a)):
		var local = a if not circuit_allows(a, b) else b
		return {"ok": false, "reason": "🗺️ %s is on the %s circuit (%s). He fights men from around home until he graduates: win on the circuit to reach National, Continental, then World level." % [local.name, circuit_label(local), String(local.get("region", ""))], "rounds": 0, "kind": "", "stakes": stakes}
	# Title eligibility: no journeyman walks straight into a world title shot.
	# Challenging a champion is a title shot even when his belt sits in a
	# neighbouring division and stakes_for() comes back empty.
	if not superfight:
		for pair in [[a, b], [b, a]]:
			if is_champion(pair[1]) and not is_champion(pair[0]) and total_fights(pair[0]) < 10:
				return {"ok": false, "reason": "🏆 %s has only %d pro fights. A world title shot needs at least 10 pro bouts on the record, amateur pedigree or not. Build the record first." % [pair[0].name, total_fights(pair[0])], "rounds": 0, "kind": "", "stakes": stakes}
	for belt in stakes:
		if is_world_belt(belt):
			var holder = champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), belt)
			var challenger = b if holder == int(a.id) else a
			if total_fights(challenger) < 10:
				return {"ok": false, "reason": "🏆 %s has only %d pro fights. A world title shot needs at least 10 pro bouts on the record, amateur pedigree or not. Build the record first." % [challenger.name, total_fights(challenger)], "rounds": 0, "kind": "", "stakes": stakes}
			if is_generated_journeyman(challenger) and not superfight:
				return {"ok": false, "reason": "🧱 %s is a generated club journeyman. He is there for prospects to learn on, not to take over the titles. The bodies will not sanction him for a world title." % challenger.name, "rounds": 0, "kind": "", "stakes": stakes}
			var body_rank = rank_of(challenger, belt)
			var eligible = body_rank <= 10 or mandatory_for(int(b.div), belt) == int(challenger.id) \
				or not challenger.regional_belts.is_empty() or not challenger.custom_belts.is_empty() \
				or bool(challenger.get("former_champion", false)) or not challenger.undisputed_divs.is_empty() \
				or (is_undefeated(challenger) and int(challenger.wins) >= 12 and body_rank <= 15) or superfight
			if not eligible:
				return {"ok": false, "reason": "🏆 %s is a %s ranked #%d with the %s. A world title shot needs a top-10 ranking, a regional belt, mandatory status, or an unbeaten run. Earn it first." % [challenger.name, tier_of(challenger), body_rank, belt_label(belt, challenger)], "rounds": 0, "kind": "", "stakes": stakes}
		elif REGIONAL_BELTS.has(belt) and mini(ra, rb) > 20 and not superfight and mini(circuit_of(a), circuit_of(b)) >= 2:
			return {"ok": false, "reason": "☆ The %s title is for the top 20. Climb first." % belt_label(belt, a), "rounds": 0, "kind": "", "stakes": stakes}
	# Comeback (v3.6): the first fight back is a journeyman, a novice or a
	# losing record. No walking straight back into a contender.
	if not superfight:
		for pair in [[a, b], [b, a]]:
			if bool(pair[0].get("comeback_pending", false)) and not comeback_opponent_ok(pair[0], pair[1]):
				return {"ok": false, "reason": "🔙 %s is coming back after retirement. His first fight back has to be a journeyman, a fellow novice or a losing record while he shakes the rust off, not %s." % [pair[0].name, pair[1].name], "rounds": 0, "kind": "", "stakes": stakes}
	# Early career (v3.3): first fights are journeymen and fellow novices
	# until the record is built, unless the amateur pedigree says otherwise.
	if not superfight:
		for pair in [[a, b], [b, a]]:
			if early_career(pair[0]) and not early_opponent_ok(pair[0], pair[1]):
				return {"ok": false, "reason": "🌱 %s has %d pro fights. Early careers are built on journeymen and fellow novices first, not established winning records. A few more learning fights, then step up." % [pair[0].name, total_fights(pair[0])], "rounds": 0, "kind": "", "stakes": stakes}
	# Step-up limits: you climb the ladder, you do not teleport up it.
	# Local club exception: a Regional/National man can always take a
	# home journeyman for rounds, even when the world rankings put them
	# far apart. That is how local scenes actually work.
	var same_region = String(a.get("region", region_of(String(a.nation)))) == String(b.get("region", region_of(String(b.nation))))
	var local_club_fight = same_region and mini(circuit_of(a), circuit_of(b)) <= 1 and (is_journeyman(a) or is_journeyman(b))
	if not superfight and not local_club_fight:
		var limit = 8
		if is_elite_amateur(a) and total_fights(a) < 10: limit = 14 # pedigree helps matchmaking, never skips the record
		elif ra <= 5: limit = 40
		elif ra <= 15: limit = 14
		elif ra <= 25: limit = 11
		if rb < ra - limit:
			return {"ok": false, "reason": "🪜 Too big a step up. Ranked #%d, %s can challenge up to #%d. Beat men nearer his level first." % [ra, a.name, maxi(1, ra - limit)], "rounds": 0, "kind": "", "stakes": stakes}
		if ra <= 10 and rb > ra + 18 and not (is_undefeated(b) and int(b.wins) >= 10):
			return {"ok": false, "reason": "🚫 The sanctioning bodies will not approve this mismatch. #%d does not fight #%d." % [ra, rb], "rounds": 0, "kind": "", "stakes": stakes}
	var kind = "Bout"
	if superfight: kind = "SUPERFIGHT"
	elif stakes.any(func(x): return is_world_belt(x)): kind = "World Title"
	elif stakes.any(func(x): return String(x).ends_with(" Title")): kind = "Regional Title"
	elif not stakes.is_empty(): kind = "Title"
	elif ra <= 15 and rb <= 15 and total_fights(a) >= 8 and total_fights(b) >= 8: kind = "Eliminator"
	elif is_undefeated(a) and is_undefeated(b): kind = "Undefeated vs Undefeated"
	return {"ok": true, "reason": "", "rounds": rounds_for(a, b, stakes, superfight), "kind": kind, "stakes": stakes}

func rounds_for(a: Dictionary, b: Dictionary, stakes: Array = [], superfight: bool = false) -> int:
	if is_bare_knuckle(): return 5 # BKFC-style: five two-minute rounds, titles included
	var cap = mini(progression_rounds(a), progression_rounds(b))
	if superfight: return 12
	for belt in stakes:
		if is_world_belt(belt) or is_custom_belt(belt): return 12 # title level, 10-fight rule already applied
	if stakes.size() == 1 and String(stakes[0]).ends_with(" Title"): return mini(8, maxi(6, cap)) # circuit title
	if not stakes.is_empty(): return mini(10, maxi(8, cap)) # regional / intercontinental
	var ra = rank_of(a); var rb = rank_of(b)
	if ra <= 15 and rb <= 15 and total_fights(a) >= 12 and total_fights(b) >= 12:
		return mini(10, cap) if cap < 12 else 10 # eliminator / main event
	return cap

func _generate_promoters() -> void:
	promoters.clear()
	if is_real_world():
		var i = 0
		for d in REAL_PROMOTERS:
			if year < int(d[4]) or year > int(d[5]): continue
			promoters.append({"id": i, "name": String(d[0]), "nick": String(d[1]), "company": String(d[1]),
				"wealth": int(d[2]), "corruption": int(d[3]), "stable": [], "offers_made": 0})
			i += 1
		if not promoters.is_empty(): return
	for i in PROMOTER_DEFS.size():
		var d: Array = PROMOTER_DEFS[i]
		promoters.append({"id": i, "name": String(d[0]), "nick": String(d[1]), "company": String(d[1]),
			"wealth": int(d[2]), "corruption": int(d[3]), "stable": [], "offers_made": 0})

func promoter_of(b: Dictionary) -> Dictionary:
	for pr in promoters:
		if int(pr.id) == int(b.get("promoter_id", -1)): return pr
	return {}

func all_venues() -> Array:
	var out: Array = []
	if is_real_world():
		for v in REAL_VENUES:
			if year >= int(v[3]) and year <= int(v[4]):
				out.append({"name": String(v[0]), "city": String(v[5]), "nation": String(v[1]), "stars": int(v[2]), "capacity": int(v[2]) * 6000, "custom": false})
	else:
		for v in VENUES:
			out.append({"name": String(v[0]), "city": "", "nation": String(v[1]), "stars": int(v[2]), "capacity": int(v[2]) * 4000, "custom": false})
	for v in custom_venues:
		out.append(v)
	return out

func pick_venue(min_stars: int = 1) -> Dictionary:
	var pool: Array = []
	for v in all_venues():
		if int(v.stars) >= min_stars: pool.append(v)
	if pool.is_empty(): pool = all_venues()
	return pool[rng.randi() % pool.size()]

func add_custom_belt(belt_name: String, div: int, colour: String) -> Dictionary:
	var clean = belt_name.strip_edges()
	if clean == "": return {}
	for cb in custom_belts:
		if String(cb.name).to_lower() == clean.to_lower(): return cb
	var cb = {"name": clean, "div": div, "colour": colour}
	custom_belts.append(cb)
	# Crown a holder in each covered division (top contender without a world belt if possible).
	var divs: Array = range(DIVISIONS.size()) if div == -1 else [div]
	for d in divs:
		var holder: Dictionary = {}
		for cand in rankings(d):
			if not is_champion(cand) and int(cand.banned_weeks) == 0:
				holder = cand; break
		if holder.is_empty() and not rankings(d).is_empty(): holder = rankings(d)[0]
		if not holder.is_empty():
			_award_belt(holder, clean, d)
			add_news("🏅 New belt created: the %s %s title. First holder: %s %s." % [clean, DIVISIONS[d] if div != -1 else "World", flag_of(holder.nation), holder.name])
	return cb

func add_custom_venue(venue_name: String, city: String, nation: String, stars: int, capacity: int) -> Dictionary:
	var clean = venue_name.strip_edges()
	if clean == "": return {}
	var v = {"name": clean, "city": city.strip_edges(), "nation": nation,
		"stars": clampi(stars, 1, 5), "capacity": maxi(500, capacity), "custom": true}
	custom_venues.append(v)
	add_news("🏟️ New venue opened: %s%s (%s, %s, capacity %d)." % [clean, ", " + v.city if v.city != "" else "", flag_of(nation), "★".repeat(int(v.stars)), int(v.capacity)])
	return v

func book_bout(a: Dictionary, b: Dictionary, weeks_ahead: int, kind: String = "", purse_mult: float = 1.0, promoter_id: int = -1, superfight: bool = false) -> Dictionary:
	var check = challenge_check(a, b, superfight, weeks_ahead)
	if not bool(check.ok): return {}
	var venue = pick_venue(4 if superfight or String(check.kind) == "World Title" else 1)
	if not superfight and mini(circuit_of(a), circuit_of(b)) == 0:
		venue = pick_regional_venue(String(a.get("region", region_of(String(a.nation)))))
	var bout = {"id": next_bout_id, "a": int(a.id), "b": int(b.id),
		"week_abs": abs_week() + maxi(1, weeks_ahead), "rounds": int(check.rounds),
		"stakes": check.stakes, "kind": kind if kind != "" else String(check.kind),
		"purse_mult": purse_mult, "promoter_id": promoter_id, "superfight": superfight,
		"venue": String(venue.name), "venue_flag": flag_of(String(venue.nation)), "capacity": int(venue.capacity),
		"stars": int(venue.stars), "div": int(b.div) if superfight else int(a.div),
		"bias_id": -1, "hype": 0, "presser_done": false, "weighin_done": false, "exhibition": false, "ticket_price": ticket_price}
	next_bout_id += 1
	# Corrupt promoter: his man gets the benefit on close cards.
	if promoter_id >= 0 and promoter_id < promoters.size():
		var pr: Dictionary = promoters[promoter_id]
		if rng.randi_range(1, 100) <= int(pr.corruption) / 2:
			bout["bias_id"] = int(a.id) if int(a.promoter_id) == promoter_id else (int(b.id) if int(b.promoter_id) == promoter_id else int(a.id))
	booked_bouts.append(bout)
	for x in [a, b]:
		x.booked_bout = int(bout.id)
		x.booked_opp = int(b.id) if x.id == a.id else int(a.id)
		x.booked_abs = int(bout.week_abs)
	var hype = ""
	if is_undefeated(a) and is_undefeated(b): hype = " Somebody's 0 has got to go!"
	add_news("📅 BOOKED (%s): %s %s vs %s %s, %d rounds at %s on %s.%s" % [String(bout.kind), flag_of(a.nation), a.name, flag_of(b.nation), b.name, int(bout.rounds), String(bout.venue), fmt_date_abs(int(bout.week_abs)), hype])
	return bout

func cancel_booking(bout: Dictionary, reason: String) -> void:
	for id in [int(bout.a), int(bout.b)]:
		var x = by_id(id)
		if not x.is_empty() and int(x.booked_bout) == int(bout.id):
			x.booked_bout = -1; x.booked_opp = -1; x.booked_abs = 0
	booked_bouts.erase(bout)
	if reason != "": add_news("📅 Bout off: %s" % reason)

func _schedule_cpu_bout(weeks_ahead: int) -> bool:
	var divs: Array = []
	for i in 3: divs.append(rng.randi() % DIVISIONS.size())
	for d in divs:
		var pool: Array = []
		for b in rankings(d):
			if not b.mine and available(b) and int(b.fights_year) < activity_year_cap() and activity_wants_fight(b): pool.append(b)
		if pool.size() < 2: continue
		# Champions and contenders get dates first; journeymen fill undercards.
		var xi = rng.randi() % mini(18, pool.size())
		var x: Dictionary = pool[xi]
		var idxs: Array = []
		for yi in range(maxi(0, xi - 14), mini(pool.size(), xi + 15)):
			if pool[yi].id != x.id: idxs.append(yi)
		idxs.shuffle()
		var cands: Array = []
		for yi in idxs:
			if cands.size() >= 6: break
			var y: Dictionary = pool[yi]
			if bool(challenge_check(x, y).ok): cands.append(y)
		if cands.is_empty(): continue
		# Prefer mandatories / rival champions for title men.
		var y: Dictionary = cands[rng.randi() % cands.size()]
		if circuit_of(x) <= 1:
			var locals: Array = cands.filter(func(c): return String(c.get("region", "")) == String(x.get("region", "")))
			if not locals.is_empty(): y = locals[rng.randi() % locals.size()]
		if is_champion(x):
			for cand in cands:
				if is_champion(cand) or mandatory_for(d, bodies()[0]) == int(cand.id):
					y = cand; break
		return not book_bout(x, y, weeks_ahead).is_empty()
	return false


## --- v4.1 weight reality ----------------------------------------------
## A frame has a natural division. Normal careers move at most two
## divisions up and one down from it. Three up is a rare tall elite
## exception. Nobody bulks from welterweight to heavyweight.
func natural_div_of(b: Dictionary) -> int:
	var nd = int(b.get("natural_div", -1))
	if nd < 0:
		nd = int(b.div)
		b["natural_div"] = nd
	return clampi(nd, 0, DIVISIONS.size() - 1)

func expected_div_for_height(height_cm: float) -> int:
	return clampi(int(round((height_cm - 155.0) / 2.2)), 0, DIVISIONS.size() - 1)

func frame_div_bounds(b: Dictionary) -> Array:
	var nd = natural_div_of(b)
	var up = 2
	# Rare three-division climb: tall for the natural weight and proven
	# elite, the Pacquiao/Crawford shape of career, not a diet accident.
	if expected_div_for_height(float(b.get("height_cm", 175.0))) >= nd + 2 and (overall(b) >= 85 or is_champion(b) or bool(b.get("former_champion", false))):
		up = 3
	return [maxi(0, nd - 1), mini(DIVISIONS.size() - 1, nd + up)]

func frame_allows_div(b: Dictionary, target: int) -> bool:
	var bounds = frame_div_bounds(b)
	return target >= int(bounds[0]) and target <= int(bounds[1])

## Repair pre-v4.1 generated fighters whose division is wildly beyond
## their height frame. Real fighters keep their real division.
func repair_absurd_weights() -> int:
	var repaired = 0
	for b in boxers:
		if b.retired or bool(b.get("real", false)) or int(b.get("booked_bout", -1)) != -1: continue
		var expected = expected_div_for_height(float(b.get("height_cm", 175.0)))
		if int(b.div) - expected < 4: continue
		_strip_title_at(int(b.div), b)
		b["natural_div"] = expected
		b.div = mini(DIVISIONS.size() - 1, expected + 2)
		var wr = div_weight_range(int(b.div))
		b.weight_kg = clampf(float(b.weight_kg), float(wr[0]) + 0.3, float(wr[1]) - 0.3)
		b["natural_kg"] = float(b.weight_kg)
		b.points = float(b.points) * 0.6
		repaired += 1
	if repaired > 0:
		_index_dirty = true
		_rank_cache.clear(); _rank_of_cache.clear(); _ovr_cache.clear(); _rank_cache_week = -999
		add_news("⚖️ Weight reality: %d fighters who had drifted far beyond their frame return to divisions their bodies can actually carry." % repaired)
	return repaired

func move_division(b: Dictionary, target: int, reason: String = "") -> bool:
	target = clampi(target, 0, DIVISIONS.size() - 1)
	if target == int(b.div) or int(b.booked_bout) != -1: return false
	if absi(target - int(b.div)) > 1: target = int(b.div) + (1 if target > int(b.div) else -1) # one division at a time
	if not reason.contains("Sandbox") and not frame_allows_div(b, target):
		var bounds = frame_div_bounds(b)
		add_news("⚖️ %s has a %s frame. His body can carry %s to %s, no further." % [b.name, DIVISIONS[natural_div_of(b)], DIVISIONS[int(bounds[0])], DIVISIONS[int(bounds[1])]])
		return false
	if abs_week() - int(b.get("div_move_abs", -999)) < 78:
		add_news("⚖️ %s cannot jump weight again yet: bodies need time to settle (78 weeks between division moves)." % b.name)
		return false
	b["div_move_abs"] = abs_week()
	b["div_moves"] = int(b.get("div_moves", 0)) + 1
	var old = int(b.div)
	_strip_title_at(old, b)
	b.div = target
	_index_dirty = true
	b.points = maxf(0.0, float(b.points) * (0.45 if target > old else 0.55)) # new division, ranking earned again
	for body in bodies():
		b.body_points[body] = float(b.body_points.get(body, b.points)) * 0.65
	var wr = div_weight_range(target)
	b.weight_kg = clampf(float(b.weight_kg), float(wr[0]) + 0.3, float(wr[1]) - 0.3) if target < DIVISIONS.size() - 1 else maxf(102.0, float(b.weight_kg))
	add_news("⚖️ %s %s moves %s from %s to %s%s." % [flag_of(b.nation), b.name, "up" if target > old else "down", DIVISIONS[old], DIVISIONS[target], " (" + reason + ")" if reason != "" else ""])
	return true

func _smart_weight_moves() -> void:
	if week % 13 != 0: return # weight moves are slow, quarterly at most
	for b in boxers:
		if b.retired or b.mine or int(b.booked_bout) != -1 or is_champion(b): continue
		if abs_week() - int(b.get("div_move_abs", -999)) < 104: continue
		var d = int(b.div)
		var big = float(b.height_cm) > 160.0 + float(d) * 2.2 + 7.0
		var struggling = int(b.losses) >= 3 and int(b.age) <= 27
		if d < DIVISIONS.size() - 1 and big and struggling and frame_allows_div(b, d + 1) and rng.randf() < 0.015:
			move_division(b, d + 1, "too big and drained at the weight")
		elif d > 0 and int(b.age) >= 32 and rank_of(b) > 18 and frame_allows_div(b, d - 1) and rng.randf() < 0.01:
			move_division(b, d - 1, "chasing one last run at a lower weight")

## --- Fight simulation ---
func style_edge(a: Dictionary, b: Dictionary) -> float:
	var sa = style_of(a); var sb = style_of(b)
	var beats = {"Outboxer": "Slugger", "Slugger": "Swarmer", "Swarmer": "Outboxer",
		"Slick Boxer": "Slugger", "Volume Puncher": "Counterpuncher", "Counterpuncher": "Swarmer"}
	if String(beats.get(sa, "")) == sb: return 3.5
	if String(beats.get(sb, "")) == sa: return -3.5
	if sa == "Slick Boxer" and sb == "Swarmer": return -2.5 # pressure is the slick man's problem
	if sb == "Slick Boxer" and sa == "Swarmer": return 2.5
	return 0.0

func tactic_mods(t: String) -> Dictionary:
	match t:
		"Pressure": return {"atk": 6.0, "def": -3.0, "drain": 1.5, "body": 0.3, "ko": 1.1}
		"Counter": return {"atk": 1.0, "def": 5.0, "drain": 0.8, "body": 0.0, "ko": 1.25}
		"Outside": return {"atk": 2.0, "def": 4.0, "drain": 0.9, "body": 0.0, "ko": 0.7}
		"Body Attack": return {"atk": 3.0, "def": -1.0, "drain": 1.2, "body": 1.0, "ko": 0.9}
		"All-Out Pace": return {"atk": 8.0, "def": -5.0, "drain": 2.0, "body": 0.2, "ko": 1.3}
		"Cover Up": return {"atk": -6.0, "def": 8.0, "drain": 0.5, "body": 0.0, "ko": 0.3}
		_: return {"atk": 0.0, "def": 0.0, "drain": 1.0, "body": 0.1, "ko": 1.0}

## --- v3.9 fightplans ----------------------------------------------------
## A plan is deliberately readable data: stance, preferred range, three
## mental states, clinch behaviour, and separate instructions for long,
## mid and close range. Old tactic strings still work everywhere.
func _fp(name: String, stance: String, range_name: String, mentality: String, crisis: String, advantage: String, clinch: String, long_r: Array, mid_r: Array, close_r: Array) -> Dictionary:
	return {"name": name, "stance": stance, "range": range_name, "mentality": mentality,
		"crisis": crisis, "advantage": advantage, "clinch": clinch,
		"long_shots": long_r[0], "long_tempo": long_r[1], "long_target": long_r[2], "long_response": long_r[3],
		"mid_shots": mid_r[0], "mid_tempo": mid_r[1], "mid_target": mid_r[2], "mid_response": mid_r[3],
		"close_shots": close_r[0], "close_tempo": close_r[1], "close_target": close_r[2], "close_response": close_r[3]}

static var _fightplan_presets_cache: Dictionary = {}

func fightplan_presets() -> Dictionary:
	if not _fightplan_presets_cache.is_empty():
		return _fightplan_presets_cache
	_fightplan_presets_cache = {
		"Balanced": _fp("Balanced", "Natural", "Adaptive", "Neutral", "Clinch & Recover", "Stay Disciplined", "Opportunistic",
			["Balanced", "Medium", "Balanced", "Step Off"], ["Balanced", "Medium", "Balanced", "Counter"], ["Hooks", "Medium", "Balanced", "Clinch"]),
		"Outside Technician": _fp("Outside Technician", "Natural", "Long", "Back Foot", "Retreat & Reset", "Stay Disciplined", "Avoid",
			["Jab Heavy", "Medium", "Head", "Step Off"], ["Cross Heavy", "Medium", "Head", "Counter"], ["Single Shots", "Low", "Head", "Clinch"]),
		"Inside Pressure": _fp("Inside Pressure", "Natural", "Close", "Front Foot", "Trade Through", "Press the Finish", "Smother & Maul",
			["Jab Heavy", "High", "Body", "Trade"], ["Hooks", "High", "Body", "Trade"], ["Uppercuts", "High", "Body", "Trade"]),
		"Counterpuncher": _fp("Counterpuncher", "Natural", "Mid", "Measured", "Cover & Counter", "Head Hunt", "Opportunistic",
			["Single Shots", "Low", "Head", "Slip & Roll"], ["Cross Heavy", "Bursts", "Head", "Counter"], ["Uppercuts", "Bursts", "Head", "Counter"]),
		"Body Snatcher": _fp("Body Snatcher", "Natural", "Close", "Front Foot", "Clinch & Recover", "Body Breakdown", "Rest & Wrestle",
			["Jab Heavy", "Medium", "Body", "Step Off"], ["Hooks", "High", "Body", "Trade"], ["Hooks", "High", "Body", "Clinch"]),
		"Volume Storm": _fp("Volume Storm", "Natural", "Mid", "Relentless", "Trade Through", "Press the Finish", "Avoid",
			["Combinations", "High", "Balanced", "Trade"], ["Combinations", "High", "Balanced", "Trade"], ["Hooks", "High", "Balanced", "Trade"]),
		"Survival Shell": _fp("Survival Shell", "Natural", "Long", "Back Foot", "Clinch & Recover", "Stay Disciplined", "Rest & Wrestle",
			["Jab Heavy", "Low", "Head", "Step Off"], ["Single Shots", "Low", "Head", "Cover Up"], ["Single Shots", "Low", "Body", "Clinch"]),
		"Finisher": _fp("Finisher", "Natural", "Mid", "Front Foot", "Trade Through", "Press the Finish", "Opportunistic",
			["Cross Heavy", "Bursts", "Head", "Counter"], ["Combinations", "High", "Head", "Trade"], ["Uppercuts", "High", "Head", "Trade"])}
	return _fightplan_presets_cache

func default_fightplan(name: String = "Balanced") -> Dictionary:
	var presets = fightplan_presets()
	return (presets.get(name, presets["Balanced"]) as Dictionary).duplicate(true)

func plan_from_tactic(tactic: String) -> Dictionary:
	match tactic:
		"Pressure": return default_fightplan("Inside Pressure")
		"Counter": return default_fightplan("Counterpuncher")
		"Outside": return default_fightplan("Outside Technician")
		"Body Attack": return default_fightplan("Body Snatcher")
		"All-Out Pace": return default_fightplan("Volume Storm")
		"Cover Up": return default_fightplan("Survival Shell")
		_: return default_fightplan("Balanced")

func normalize_fightplan(value: Variant) -> Dictionary:
	if typeof(value) == TYPE_STRING:
		return plan_from_tactic(String(value))
	var base = default_fightplan("Balanced")
	if typeof(value) != TYPE_DICTIONARY:
		return base
	var src: Dictionary = value
	for k in base.keys():
		if src.has(k):
			base[k] = src[k]
	base["name"] = String(base.get("name", "Custom Plan")).strip_edges()
	if String(base["name"]) == "": base["name"] = "Custom Plan"
	var checks = {"stance": PLAN_STANCES, "range": PLAN_RANGES, "mentality": PLAN_MENTALITIES,
		"crisis": PLAN_CRISIS, "advantage": PLAN_ADVANTAGE, "clinch": PLAN_CLINCH}
	for k in checks.keys():
		if not (checks[k] as Array).has(String(base.get(k, ""))):
			base[k] = default_fightplan("Balanced")[k]
	for prefix in ["long", "mid", "close"]:
		if not PLAN_SHOTS.has(String(base.get(prefix + "_shots", ""))): base[prefix + "_shots"] = "Balanced"
		if not PLAN_TEMPOS.has(String(base.get(prefix + "_tempo", ""))): base[prefix + "_tempo"] = "Medium"
		if not PLAN_TARGETS.has(String(base.get(prefix + "_target", ""))): base[prefix + "_target"] = "Balanced"
		if not PLAN_RESPONSES.has(String(base.get(prefix + "_response", ""))): base[prefix + "_response"] = "Counter"
	return base

func fightplan_summary(plan_value: Variant) -> String:
	var p = normalize_fightplan(plan_value)
	return "%s · %s range · %s · clinch: %s" % [String(p.name), String(p.range), String(p.mentality), String(p.clinch)]

func recommended_fightplan(b: Dictionary, opp: Dictionary = {}) -> Dictionary:
	var plan: Dictionary
	match style_of(b):
		"Outboxer", "Slick Boxer": plan = default_fightplan("Outside Technician")
		"Swarmer": plan = default_fightplan("Inside Pressure")
		"Slugger": plan = default_fightplan("Finisher")
		"Counterpuncher": plan = default_fightplan("Counterpuncher")
		"Volume Puncher": plan = default_fightplan("Volume Storm")
		_: plan = default_fightplan("Balanced")
	if not opp.is_empty():
		var reach_edge = float(b.get("reach_cm", 175.0)) - float(opp.get("reach_cm", 175.0))
		if reach_edge >= 7.0 and String(plan.range) == "Adaptive":
			plan["range"] = "Long"
		elif reach_edge <= -7.0 and String(plan.range) == "Adaptive":
			plan["range"] = "Close"
		if _at(opp, "chin") <= 52.0 and _at(b, "power") >= 72.0:
			plan["advantage"] = "Press the Finish"
		if _at(b, "stamina") <= 52.0:
			plan["mentality"] = "Measured"
			plan["long_tempo"] = "Low"
			plan["mid_tempo"] = "Bursts"
	return plan

## The opposing corner is not a random tactic. It starts from the man's
## style and body, then adapts to score, damage, energy and what landed.
func ai_fightplan(f: Dictionary, b: Dictionary, opp: Dictionary, side: int) -> Dictionary:
	var plan = recommended_fightplan(b, opp)
	if f.is_empty():
		return plan
	var hp = float(f.get("hp_a" if side == 0 else "hp_b", 80.0))
	var opp_hp = float(f.get("hp_b" if side == 0 else "hp_a", 80.0))
	var stam = float(f.get("stam_a" if side == 0 else "stam_b", 80.0))
	var score = int(f.get("score_a" if side == 0 else "score_b", 0))
	var opp_score = int(f.get("score_b" if side == 0 else "score_a", 0))
	var round_now = int(f.get("round", 0))
	var rounds_total = int(f.get("rounds_total", 12))
	if hp < 34.0 or stam < 24.0:
		plan = default_fightplan("Survival Shell")
		plan["name"] = "Survive and Steal"
	elif opp_hp < 38.0:
		plan = default_fightplan("Finisher")
		plan["name"] = "Finish Him"
	elif round_now >= rounds_total - 3 and score < opp_score:
		plan = default_fightplan("Volume Storm" if _at(b, "stamina") >= 62.0 else "Finisher")
		plan["name"] = "Need the Rounds"
	elif round_now >= rounds_total - 3 and score > opp_score + 2 and _at(b, "ring_iq") >= 62.0:
		plan = default_fightplan("Outside Technician")
		plan["name"] = "Bank the Lead"
	var last: Dictionary = f.get("last_round", {})
	if not last.is_empty():
		var taken = int(last.get("landed_b" if side == 0 else "landed_a", 0))
		var dealt = int(last.get("landed_a" if side == 0 else "landed_b", 0))
		var body_taken = float(last.get("body_to_a" if side == 0 else "body_to_b", 0.0))
		if taken >= dealt + 8 and hp >= 40.0:
			plan["range"] = "Close" if String(plan.range) == "Long" else "Long"
			plan["name"] = "Change the Picture"
		if body_taken > 4.0:
			plan["clinch"] = "Rest & Wrestle"
			plan["close_response"] = "Clinch"
	return normalize_fightplan(plan)

func _range_preference(plan: Dictionary, b: Dictionary, opp: Dictionary) -> Array:
	match String(plan.range):
		"Long": return [0.64, 0.27, 0.09]
		"Mid": return [0.24, 0.52, 0.24]
		"Close": return [0.08, 0.27, 0.65]
		_:
			var reach_edge = float(b.get("reach_cm", 175.0)) - float(opp.get("reach_cm", 175.0))
			if reach_edge >= 6.0 or style_of(b) in ["Outboxer", "Slick Boxer"]:
				return [0.52, 0.34, 0.14]
			if reach_edge <= -6.0 or style_of(b) in ["Swarmer", "Slugger"]:
				return [0.12, 0.34, 0.54]
			return [0.30, 0.44, 0.26]

func _range_shares(f: Dictionary, a: Dictionary, b: Dictionary, pa: Dictionary, pb: Dictionary) -> Dictionary:
	var pref_a = _range_preference(pa, a, b)
	var pref_b = _range_preference(pb, b, a)
	var ring = float(f.get("ring_size", 20))
	var scores: Array = []
	for i in 3:
		var ability_a = 0.0
		var ability_b = 0.0
		if i == 0:
			ability_a = (_at(a, "footwork") + _at(a, "jab") + clampf(float(a.get("reach_cm", 175.0)) - float(b.get("reach_cm", 175.0)), -15.0, 15.0) * 1.4) / 3.0
			ability_b = (_at(b, "footwork") + _at(b, "jab") + clampf(float(b.get("reach_cm", 175.0)) - float(a.get("reach_cm", 175.0)), -15.0, 15.0) * 1.4) / 3.0
		elif i == 1:
			ability_a = (_at(a, "footwork") + _at(a, "ring_iq") + _at(a, "dexterity")) / 3.0
			ability_b = (_at(b, "footwork") + _at(b, "ring_iq") + _at(b, "dexterity")) / 3.0
		else:
			ability_a = (_at(a, "aggression") + _at(a, "strength") + _at(a, "hook")) / 3.0
			ability_b = (_at(b, "aggression") + _at(b, "strength") + _at(b, "hook")) / 3.0
		var ring_adj = 0.0
		if i == 0: ring_adj = (ring - 20.0) * 0.012
		elif i == 2: ring_adj = (20.0 - ring) * 0.014
		scores.append(maxf(0.03, (float(pref_a[i]) + float(pref_b[i])) * 0.5 + (ability_a - ability_b) * 0.0018 + ring_adj))
	var total = float(scores[0]) + float(scores[1]) + float(scores[2])
	var shares = [float(scores[0]) / total, float(scores[1]) / total, float(scores[2]) / total]
	var control_a = 0.5
	for i in 3:
		control_a += float(shares[i]) * (float(pref_a[i]) - float(pref_b[i])) * 0.42
	return {"shares": shares, "control_a": clampf(control_a, 0.08, 0.92), "control_b": clampf(1.0 - control_a, 0.08, 0.92)}

func _plan_state(f: Dictionary, side: int) -> String:
	var hp = float(f.get("hp_a" if side == 0 else "hp_b", 80.0))
	var opp_hp = float(f.get("hp_b" if side == 0 else "hp_a", 80.0))
	var stam = float(f.get("stam_a" if side == 0 else "stam_b", 80.0))
	var kd_taken = int(f.get("kd_a" if side == 0 else "kd_b", 0))
	var kd_dealt = int(f.get("kd_b" if side == 0 else "kd_a", 0))
	if hp < 38.0 or stam < 22.0 or (kd_taken > kd_dealt and hp < 55.0):
		return "crisis"
	if opp_hp < 42.0 or kd_dealt > kd_taken:
		return "advantage"
	return "primary"

func _single_plan_mods(f: Dictionary, b: Dictionary, opp: Dictionary, plan: Dictionary, shares: Array, side: int) -> Dictionary:
	var m = {"atk": 0.0, "def": 0.0, "drain": 1.0, "body": 0.10, "ko": 1.0,
		"volume": 1.0, "accuracy": 0.0, "damage_mult": 1.0, "jab_share": 0.0,
		"power_share": 0.0, "cut": 0.0, "clinch_amount": 0.0, "range_control": 0.5}
	match String(plan.mentality):
		"Front Foot": m.atk += 3.2; m.def -= 1.6; m.drain *= 1.22; m.volume *= 1.10
		"Back Foot": m.atk += 0.8; m.def += 3.0; m.drain *= 0.88; m.volume *= 0.88; m.ko *= 0.88
		"Measured": m.atk += 0.6; m.def += 1.6; m.drain *= 0.84; m.volume *= 0.86; m.accuracy += 0.018
		"Relentless": m.atk += 4.6; m.def -= 3.2; m.drain *= 1.48; m.volume *= 1.28; m.ko *= 1.08
	match String(plan.clinch):
		"Opportunistic": m.clinch_amount += 0.18
		"Rest & Wrestle": m.clinch_amount += 0.46; m.def += 1.4; m.volume *= 0.90; m.drain *= 0.90
		"Smother & Maul": m.clinch_amount += 0.72; m.atk += 1.2; m.def += 0.6; m.volume *= 0.94; m.drain *= 1.10
	var prefixes = ["long", "mid", "close"]
	for i in 3:
		var w = float(shares[i])
		var prefix = String(prefixes[i])
		match String(plan.get(prefix + "_tempo", "Medium")):
			"Low": m.volume *= lerpf(1.0, 0.72, w); m.drain *= lerpf(1.0, 0.74, w); m.atk -= 1.4 * w; m.def += 1.0 * w
			"High": m.volume *= lerpf(1.0, 1.30, w); m.drain *= lerpf(1.0, 1.34, w); m.atk += 2.0 * w; m.def -= 1.5 * w
			"Bursts": m.volume *= lerpf(1.0, 1.08, w); m.drain *= lerpf(1.0, 1.08, w); m.atk += 1.2 * w; m.ko *= lerpf(1.0, 1.10, w); m.accuracy -= 0.010 * w
		match String(plan.get(prefix + "_shots", "Balanced")):
			"Jab Heavy": m.jab_share += 0.20 * w; m.power_share -= 0.08 * w; m.volume *= lerpf(1.0, 1.08, w); m.accuracy += 0.026 * w; m.atk += 1.0 * w; m.def += 1.0 * w; m.ko *= lerpf(1.0, 0.82, w)
			"Cross Heavy": m.power_share += 0.16 * w; m.volume *= lerpf(1.0, 0.92, w); m.ko *= lerpf(1.0, 1.13, w); m.atk += 1.1 * w
			"Hooks": m.power_share += 0.10 * w; m.body += 0.10 * w; m.volume *= lerpf(1.0, 1.06, w); m.ko *= lerpf(1.0, 1.06, w); m.def -= 0.5 * w
			"Uppercuts": m.power_share += 0.14 * w; m.volume *= lerpf(1.0, 0.94, w); m.accuracy -= 0.015 * w; m.ko *= lerpf(1.0, 1.15, w); m.atk += 0.8 * w
			"Combinations": m.volume *= lerpf(1.0, 1.19, w); m.drain *= lerpf(1.0, 1.18, w); m.atk += 1.6 * w; m.def -= 1.0 * w; m.accuracy += 0.010 * w
			"Single Shots": m.volume *= lerpf(1.0, 0.72, w); m.drain *= lerpf(1.0, 0.78, w); m.accuracy += 0.036 * w; m.ko *= lerpf(1.0, 1.18, w); m.atk += 0.5 * w; m.def += 1.0 * w
		match String(plan.get(prefix + "_target", "Balanced")):
			"Head": m.body -= 0.06 * w; m.ko *= lerpf(1.0, 1.07, w); m.cut += 0.05 * w; m.damage_mult *= lerpf(1.0, 1.03, w)
			"Body": m.body += 0.82 * w; m.damage_mult *= lerpf(1.0, 0.96, w); m.ko *= lerpf(1.0, 0.94, w)
			"Cuts & Swelling": m.cut += 0.18 * w; m.accuracy += 0.010 * w; m.ko *= lerpf(1.0, 0.96, w)
			_: m.body += 0.08 * w
		match String(plan.get(prefix + "_response", "Counter")):
			"Cover Up": m.def += 4.0 * w; m.atk -= 3.0 * w; m.volume *= lerpf(1.0, 0.74, w); m.ko *= lerpf(1.0, 0.72, w)
			"Clinch": m.def += 2.5 * w; m.clinch_amount += 0.36 * w; m.volume *= lerpf(1.0, 0.80, w)
			"Counter": m.def += 3.0 * w; m.atk += 1.5 * w; m.ko *= lerpf(1.0, 1.18, w); m.volume *= lerpf(1.0, 0.86, w)
			"Slip & Roll": m.def += 3.5 * w; m.atk += 0.5 * w; m.accuracy += 0.020 * w
			"Step Off": m.def += 3.0 * w; m.volume *= lerpf(1.0, 0.90, w); m.drain *= lerpf(1.0, 0.94, w)
			"Trade": m.atk += 3.0 * w; m.def -= 3.0 * w; m.volume *= lerpf(1.0, 1.12, w); m.ko *= lerpf(1.0, 1.12, w)
	var state = _plan_state(f, side)
	m["state"] = state
	if state == "crisis":
		match String(plan.crisis):
			"Clinch & Recover": m.def += 3.0; m.atk -= 2.5; m.volume *= 0.72; m.clinch_amount += 0.45; m.drain *= 0.72
			"Cover & Counter": m.def += 4.2; m.atk -= 0.5; m.volume *= 0.78; m.ko *= 1.18
			"Trade Through": m.atk += 3.5; m.def -= 3.5; m.volume *= 1.16; m.drain *= 1.25; m.ko *= 1.12
			"Retreat & Reset": m.def += 3.6; m.atk -= 1.5; m.volume *= 0.82; m.drain *= 0.82
	elif state == "advantage":
		match String(plan.advantage):
			"Press the Finish": m.atk += 3.6; m.def -= 2.4; m.volume *= 1.18; m.drain *= 1.24; m.ko *= 1.18
			"Stay Disciplined": m.def += 2.4; m.atk += 0.6; m.volume *= 0.92; m.accuracy += 0.018
			"Body Breakdown": m.body += 0.65; m.atk += 1.6; m.volume *= 1.08; m.damage_mult *= 0.98
			"Head Hunt": m.body -= 0.08; m.atk += 2.2; m.ko *= 1.16; m.cut += 0.08
	var natural = String(b.get("stance", "Orthodox"))
	if String(plan.stance) == "Switch-hitter":
		if _at(b, "ring_iq") >= 70.0:
			m.atk += 1.4; m.def += 1.2; m.accuracy += 0.012
		else:
			m.atk -= 1.2; m.def -= 1.4; m.accuracy -= 0.018
	elif String(plan.stance) != "Natural" and String(plan.stance) != natural:
		if _at(b, "ring_iq") >= 78.0:
			m.atk += 0.7; m.def += 0.5
		else:
			m.atk -= 1.8; m.def -= 1.6; m.accuracy -= 0.020
	if natural == "Southpaw" and String(opp.get("stance", "Orthodox")) == "Orthodox":
		m.atk += 0.55
	# Plan instructions are layered, so scale the summed attack/defence
	# back to the old tactic range. Without this, pressure and volume
	# plans stack into near-certain stoppages.
	m.atk = clampf(float(m.atk) * 0.65, -6.0, 6.5)
	m.def = clampf(float(m.def) * 0.65, -5.0, 6.5)
	m.drain = clampf(float(m.drain), 0.45, 2.10)
	m.body = clampf(float(m.body), 0.0, 1.45)
	m.ko = clampf(float(m.ko), 0.55, 1.55)
	m.volume = clampf(float(m.volume), 0.45, 1.65)
	m.clinch_amount = clampf(float(m.clinch_amount), 0.0, 1.25)
	return m

func _plan_pair_mods(f: Dictionary, a: Dictionary, b: Dictionary, pa: Dictionary, pb: Dictionary) -> Array:
	var range_info = _range_shares(f, a, b, pa, pb)
	var shares: Array = range_info.shares
	var ma = _single_plan_mods(f, a, b, pa, shares, 0)
	var mb = _single_plan_mods(f, b, a, pb, shares, 1)
	ma["range_control"] = float(range_info.control_a)
	mb["range_control"] = float(range_info.control_b)
	ma.atk += (float(range_info.control_a) - 0.5) * 3.2
	mb.atk += (float(range_info.control_b) - 0.5) * 3.2
	ma.def += (float(range_info.control_a) - 0.5) * 2.0
	mb.def += (float(range_info.control_b) - 0.5) * 2.0
	var ref_clinch = float(f.get("ref_clinch_tolerance", 0.65))
	var suppress_a = clampf(float(mb.clinch_amount) * ref_clinch * 0.16, 0.0, 0.20)
	var suppress_b = clampf(float(ma.clinch_amount) * ref_clinch * 0.16, 0.0, 0.20)
	ma["clinch_suppress"] = suppress_b
	mb["clinch_suppress"] = suppress_a
	ma.damage_mult *= 1.0 - suppress_a
	mb.damage_mult *= 1.0 - suppress_b
	return [ma, mb, range_info]

func _round_events(f: Dictionary, a: Dictionary, b: Dictionary, summary: Dictionary) -> Array:
	if bool(f.get("fast", false)):
		return []
	var events: Array = []
	var shares: Array = summary.get("range_shares", [0.33, 0.34, 0.33])
	var range_names = ["long range", "mid range", "close range"]
	var dominant = 0
	for i in 3:
		if float(shares[i]) > float(shares[dominant]): dominant = i
	var landed_a = int(summary.get("landed_a", 0))
	var landed_b = int(summary.get("landed_b", 0))
	var leader = a if landed_a >= landed_b else b
	var trailer = b if leader == a else a
	var templates = [
		"%s establishes the terms at %s." % [leader.name, range_names[dominant]],
		"%s probes behind the jab while %s looks for the angle." % [a.name, b.name],
		"%s steps in with a combination and forces %s to reset." % [leader.name, trailer.name],
		"They trade in the pocket, neither man giving the centre away.",
		"%s digs to the body and makes %s hold his feet." % [leader.name, trailer.name],
		"%s slips outside and answers before %s can set again." % [trailer.name, leader.name],
		"The referee separates a clinch and waves them back to work.",
		"%s backs %s toward the ropes with straight punching." % [leader.name, trailer.name],
		"%s covers up under fire, then fires back in a short burst." % [trailer.name],
		"A clean right hand from %s snaps the head back." % [leader.name],
		"%s circles off and steals the last exchange of the minute." % [trailer.name],
		"The crowd rises as both men let their hands go."]
	var pos_a = Vector2(0.24, 0.72)
	var pos_b = Vector2(0.76, 0.28)
	for i in templates.size():
		var target = Vector2(0.5 + rng.randf_range(-0.24, 0.24), 0.5 + rng.randf_range(-0.24, 0.24))
		var gap = lerpf(0.34, 0.10, float(shares[2]))
		if dominant == 0: gap = 0.36
		elif dominant == 1: gap = 0.24
		var angle = rng.randf_range(0.0, TAU)
		pos_a = (target + Vector2(cos(angle), sin(angle)) * gap * 0.5).clamp(Vector2(0.08, 0.08), Vector2(0.92, 0.92))
		pos_b = (target - Vector2(cos(angle), sin(angle)) * gap * 0.5).clamp(Vector2(0.08, 0.08), Vector2(0.92, 0.92))
		events.append({"at": float(i + 1) / float(templates.size() + 1), "text": templates[i],
			"pos_a": [pos_a.x, pos_a.y], "pos_b": [pos_b.x, pos_b.y], "range": range_names[dominant]})
	if int(summary.get("kd_a", 0)) > 0:
		events.append({"at": 0.82, "text": "%s is down. The referee begins the count." % a.name, "pos_a": [0.42, 0.62], "pos_b": [0.72, 0.30], "range": "knockdown"})
	if int(summary.get("kd_b", 0)) > 0:
		events.append({"at": 0.84, "text": "%s is down. The referee begins the count." % b.name, "pos_a": [0.28, 0.70], "pos_b": [0.58, 0.38], "range": "knockdown"})
	events.sort_custom(func(x, y): return float(x.at) < float(y.at))
	return events

## Corner advice from evidence, not generic flavour. It names the problem
## and the adjustment the player can actually make before the next bell.
func corner_advice(f: Dictionary, side: int) -> Dictionary:
	var me = by_id(int(f.get("a" if side == 0 else "b", -1)))
	var opp = by_id(int(f.get("b" if side == 0 else "a", -1)))
	var advice: Array = []
	var suggested = "Balanced"
	var hp = float(f.get("hp_a" if side == 0 else "hp_b", 80.0))
	var opp_hp = float(f.get("hp_b" if side == 0 else "hp_a", 80.0))
	var stam = float(f.get("stam_a" if side == 0 else "stam_b", 80.0))
	var score = int(f.get("score_a" if side == 0 else "score_b", 0))
	var opp_score = int(f.get("score_b" if side == 0 else "score_a", 0))
	var last: Dictionary = f.get("last_round", {})
	if hp < 34.0 or stam < 24.0:
		advice.append("Survival first: clinch, cover, and stop trading in the pocket.")
		suggested = "Survival Shell"
	elif opp_hp < 38.0:
		advice.append("He is ready to go. Press with combinations, but do not square up.")
		suggested = "Finisher"
	if not last.is_empty():
		var dealt = int(last.get("landed_a" if side == 0 else "landed_b", 0))
		var taken = int(last.get("landed_b" if side == 0 else "landed_a", 0))
		var thrown = int(last.get("thrown_a" if side == 0 else "thrown_b", 0))
		var control = float(last.get("control_a" if side == 0 else "control_b", 0.5))
		var body_dealt = float(last.get("body_to_b" if side == 0 else "body_to_a", 0.0))
		if control < 0.40:
			advice.append("You lost the range battle. Change the preferred range instead of repeating the same entries.")
			suggested = "Inside Pressure" if float(me.get("reach_cm", 175.0)) < float(opp.get("reach_cm", 175.0)) else "Outside Technician"
		if thrown >= 45 and dealt <= maxi(6, thrown / 5):
			advice.append("Too many punches are hitting gloves. Shorten the combinations and pick single counters.")
			suggested = "Counterpuncher"
		if taken >= dealt + 8:
			advice.append("He outlanded you clearly. Tighten the response after your own shots.")
		if body_dealt > 4.5:
			advice.append("The body work is telling. Keep investing downstairs before hunting the head.")
			suggested = "Body Snatcher"
	if int(f.get("round", 0)) >= int(f.get("rounds_total", 12)) - 3 and score < opp_score:
		advice.append("You need rounds. Raise the tempo now rather than waiting for the last bell.")
		suggested = "Volume Storm"
	elif int(f.get("round", 0)) >= int(f.get("rounds_total", 12)) - 3 and score > opp_score + 2:
		advice.append("Protect the lead with distance, jabs and clinches after exchanges.")
		suggested = "Outside Technician"
	if advice.is_empty():
		advice.append("The plan is working. Keep the same range and make him solve it again.")
		suggested = String(normalize_fightplan(f.get("plan_a" if side == 0 else "plan_b", {})).name)
	return {"advice": advice.slice(0, 3), "suggested": suggested}

func throw_towel(f: Dictionary, side: int) -> String:
	if bool(f.get("done", false)):
		return ""
	var loser = by_id(int(f.get("a" if side == 0 else "b", -1)))
	var winner = by_id(int(f.get("b" if side == 0 else "a", -1)))
	f["done"] = true
	f["winner"] = int(winner.id)
	f["method"] = "RTD"
	var line = "R%d: %s's corner throws in the towel. %s wins by retirement." % [int(f.get("round", 0)), loser.name, winner.name]
	(f.log as Array).append(line)
	return line


## --- v3.4 fight engine ---------------------------------------------------
## Endings are decided by every stat, not power alone. Offence (punch
## skills, speed, accuracy, IQ, volume) vs defence (guarding, reflexes,
## footwork, IQ) decides who lands; power vs chin/toughness decides how
## much it hurts; stamina, age, experience and accumulated damage decide
## who fades. Absolute tier no longer kills: two elite men mostly go
## rounds, two club men mostly go rounds, mismatches end early.
func _at(b: Dictionary, k: String, fb: float = 60.0) -> float:
	return float(b.attrs.get(k, fb))

func _experience(b: Dictionary) -> float:
	return clampf(float(total_fights(b)) * 0.12, 0.0, 3.0) + clampf(float(b.get("pedigree", 0)) * 0.02, 0.0, 1.6)

func _offence(b: Dictionary, stam: float) -> float:
	var punch = (_at(b, "jab") + _at(b, "cross") + _at(b, "hook") + _at(b, "uppercut")) / 4.0
	var v = punch * 0.34 + _at(b, "hand_speed", _at(b, "speed")) * 0.16 + _at(b, "dexterity") * 0.14 \
		+ _at(b, "ring_iq") * 0.12 + _at(b, "cunning") * 0.08 + _at(b, "aggression") * 0.08 \
		+ _at(b, "footwork") * 0.08
	v += _experience(b)
	if int(b.age) > 34: v -= float(int(b.age) - 34) * 0.55
	if int(b.age) < 21: v -= float(21 - int(b.age)) * 0.4
	var fit = 0.94 + float(b.fitness) / 600.0 + float(b.morale) / 2500.0
	if bool(b.ped_using): fit *= 1.05
	if int(b.get("comeback_rust", 0)) > 0: v -= 2.6 # timing is the last thing back
	return v * fit * (0.74 + 0.26 * stam / 100.0)

func _defence_score(b: Dictionary, stam: float) -> float:
	var v = _at(b, "defence") * 0.30 + _at(b, "guarding") * 0.24 + _at(b, "reflexes") * 0.15 \
		+ _at(b, "footwork") * 0.16 + _at(b, "ring_iq") * 0.15
	v += _experience(b) * 0.7
	if int(b.get("comeback_rust", 0)) > 0: v -= 2.2
	if int(b.age) > 34: v -= float(int(b.age) - 34) * 0.7 # reflexes go first
	return v * (0.78 + 0.22 * stam / 100.0)

func _durability(b: Dictionary) -> float:
	var v = 64.0 + _at(b, "chin") * 0.20 + _at(b, "toughness") * 0.15 + _at(b, "stamina") * 0.07
	v -= maxf(0.0, float(int(b.age) - 33)) * 1.1
	v -= clampf(float(b.get("damage", 0.0)) * 0.10, 0.0, 12.0) # a career of wars
	if int(b.get("comeback_rust", 0)) > 0: v -= 2.0 # chin remembers the layoff
	return clampf(v, 60.0, 110.0)

func _round_damage(att: Dictionary, def: Dictionary, qual: float, hp_def: float, stam_def: float, mods: Dictionary, mult: float) -> float:
	# Base attrition both men take, scaled by how cleanly he is being hit,
	# puncher's power/strength against chin/toughness, and late-fight fade.
	var base = 5.60 + qual * 0.26 + maxf(0.0, qual - 12.0) * 0.20
	var power_f = 0.55 + _at(att, "power") / 170.0 + _at(att, "strength") / 1100.0
	var chin_f = 1.28 - _at(def, "chin") / 190.0 - _at(def, "toughness") / 800.0
	var fade = 1.0 + maxf(0.0, 42.0 - stam_def) / 135.0 + maxf(0.0, 42.0 - hp_def) / 175.0
	var body_f = 1.0 + float(mods.body) * 0.10
	var style_f = 0.76 if style_of(att) in ["Slick Boxer", "Volume Puncher"] else (1.10 if style_of(att) == "Slugger" else 1.0)
	return clampf(base, 0.25, 10.5) * power_f * chin_f * fade * body_f * style_f * mult

func _kd_chance(att: Dictionary, def: Dictionary, qual: float, dmg: float, hp_def: float, stam_def: float, mods: Dictionary) -> float:
	# Single-shot knockdowns are rare events: power over chin, a clean
	# counter, tired legs, accumulated damage. Not a per-round lottery.
	var p = 0.002
	p += maxf(0.0, _at(att, "power") - _at(def, "chin")) * 0.0007
	p += maxf(0.0, qual - 9.0) * 0.016
	p += maxf(0.0, dmg - 6.5) * 0.006
	p += maxf(0.0, 38.0 - stam_def) * 0.00045
	p += maxf(0.0, 38.0 - hp_def) * 0.00055
	p *= float(mods.ko)
	if style_of(att) in ["Slick Boxer", "Volume Puncher"]: p *= 0.45 # decision merchants drop men rarely
	if style_of(att) == "Slugger": p *= 1.15
	if qual < 20.0: p *= 0.42 # routine knockdowns stay rare; mismatches still drop men
	return clampf(p, 0.0, 0.17)

func _empty_stats() -> Dictionary:
	var s = {}
	for p in PUNCHES: s[p] = [0, 0]
	return s

func new_fight(a: Dictionary, b: Dictionary, rounds_total: int, stakes: Array = [], opts: Dictionary = {}) -> Dictionary:
	if stakes.is_empty() and int(a.div) == int(b.div): stakes = stakes_for(a, b)
	if not opts.has("referee"):
		var ref = assign_referee()
		opts["referee"] = ref.name
		opts["ref_sensitivity"] = ref.sensitivity
	var ring_size = int(opts.get("ring_size", 0))
	if ring_size <= 0:
		if not stakes.is_empty(): ring_size = [20, 22, 24][rng.randi() % 3]
		elif rounds_total >= 10: ring_size = [20, 22][rng.randi() % 2]
		elif rounds_total <= 6: ring_size = [16, 18, 20][rng.randi() % 3]
		else: ring_size = [18, 20, 22][rng.randi() % 3]
	var ref_level = String(opts.get("ref_sensitivity", "Standard"))
	var judge_tastes = ["Damage", "Aggression", "Clean punching"]
	judge_tastes.shuffle()
	var judge_names = ["M. Alvarez", "J. Okafor", "E. Novak", "R. Castillo", "S. Whitaker", "T. Brennan"]
	judge_names.shuffle()
	var judge_profiles: Array = []
	for j in 3:
		judge_profiles.append({"name": judge_names[j], "taste": judge_tastes[j]})
	return {"a": a.id, "b": b.id, "rounds_total": rounds_total, "round": 0,
		"hp_a": _durability(a), "hp_b": _durability(b), "stam_a": _cut_stamina(a), "stam_b": _cut_stamina(b),
		"score_a": 0, "score_b": 0, "kd_a": 0, "kd_b": 0, "log": [],
		"done": false, "winner": -1, "method": "", "body_a": 0.0, "body_b": 0.0,
		"fouls_a": 0, "fouls_b": 0, "cuts_a": false, "cuts_b": false,
		"stakes": stakes, "stats_a": _empty_stats(), "stats_b": _empty_stats(),
		"judges": [[], [], []], "injuries_a": [], "injuries_b": [],
		"deductions_a": 0, "deductions_b": 0,
		"div": int(opts.get("div", a.div)), "purse_mult": float(opts.get("purse_mult", 1.0)),
		"bias_id": int(opts.get("bias_id", -1)), "superfight": bool(opts.get("superfight", false)),
		"kind": String(opts.get("kind", "")), "commentary_used": [], "last_count": {}, "exhibition": bool(opts.get("exhibition", false)), "history": bool(opts.get("history", false)),
		"count_log": [], "kd_round_a": 0, "kd_round_b": 0, "momentum": 0.0,
		"three_kd_rule": bool(opts.get("three_kd_rule", true)), "count_out": false,
		"bare_knuckle": is_bare_knuckle(), "round_minutes": 2 if is_bare_knuckle() else 3,
		"referee": String(opts.get("referee", "")), "ref_sensitivity": String(opts.get("ref_sensitivity", "")), "fast": bool(opts.get("fast", false)),
		"venue": String(opts.get("venue", "")), "venue_flag": String(opts.get("venue_flag", "")),
		"ring_size": ring_size, "standing_count": false, "saved_by_bell": "final round only",
		"ref_clinch_tolerance": clampf((0.88 if ref_level == "Lenient" else (0.38 if ref_level == "Strict" else 0.64)) + rng.randf_range(-0.08, 0.08), 0.20, 0.98),
		"ref_injury_tolerance": clampf((0.82 if ref_level == "Lenient" else (0.34 if ref_level == "Strict" else 0.58)) + rng.randf_range(-0.08, 0.08), 0.15, 0.95),
		"judge_profiles": judge_profiles, "plan_a": recommended_fightplan(a, b), "plan_b": recommended_fightplan(b, a),
		"plan_history": [], "round_summaries": [], "last_round": {}}

## A brutal cut buys size and costs engine. Skill at cutting softens it.
func _cut_stamina(b: Dictionary) -> float:
	_ensure_v38(b)
	var cut = maxf(0.0, float(b.walking_kg) - float(b.weight_kg))
	var drain = clampf((cut - 3.0) * 1.6 - float(int(b.cut_skill) - 50) / 12.0, 0.0, 14.0)
	if int(b.age) >= 34: drain += 2.0
	return 100.0 - drain

func punch_totals(stats: Dictionary) -> Array:
	var landed = 0
	var thrown = 0
	for p in PUNCHES:
		landed += int(stats[p][0]); thrown += int(stats[p][1])
	return [landed, thrown]

func _gen_punch_stats(f: Dictionary, a: Dictionary, b: Dictionary, dmg_to_b: float, dmg_to_a: float, tactic_a: Variant, tactic_b: Variant, plan_mods: Array = []) -> void:
	for side in 2:
		var x = a if side == 0 else b
		var y = b if side == 0 else a
		var stats: Dictionary = f.stats_a if side == 0 else f.stats_b
		var plan = normalize_fightplan(tactic_a if side == 0 else tactic_b)
		var mods: Dictionary = plan_mods[side] if plan_mods.size() > side else {}
		var stam = float(f.stam_a) if side == 0 else float(f.stam_b)
		var volume = 16.0 + float(x.attrs.aggression) * 0.20 + float(x.attrs.hand_speed) * 0.12
		volume *= float(mods.get("volume", 1.0))
		volume *= 0.55 + 0.45 * stam / 100.0
		var total_thrown = maxi(4, int(round(volume * rng.randf_range(0.8, 1.2))))
		var southpaw = String(x.stance) == "Southpaw"
		# punch mix by style and attributes; lead hand throws the jab
		var mix = {
			"jab_l": 0.30, "jab_r": 0.01, "cross_l": 0.01, "cross_r": 0.14,
			"hook_l": 0.17, "hook_r": 0.11, "uppercut_l": 0.10, "uppercut_r": 0.16}
		if southpaw:
			mix = {"jab_l": 0.01, "jab_r": 0.30, "cross_l": 0.14, "cross_r": 0.01,
				"hook_l": 0.11, "hook_r": 0.17, "uppercut_l": 0.16, "uppercut_r": 0.10}
		var shares: Array = f.get("last_range_shares", [0.33, 0.34, 0.33])
		var lead_jab = "jab_r" if southpaw else "jab_l"
		var rear_cross = "cross_l" if southpaw else "cross_r"
		mix[lead_jab] += float(mods.get("jab_share", 0.0)) + float(shares[0]) * 0.08 - float(shares[2]) * 0.07
		mix[rear_cross] += float(mods.get("power_share", 0.0)) * 0.55 + float(shares[0]) * 0.03
		mix["hook_l"] += float(shares[2]) * 0.07 + float(mods.get("body", 0.1)) * 0.035
		mix["hook_r"] += float(shares[2]) * 0.05
		mix["uppercut_l"] += float(shares[2]) * 0.04
		mix["uppercut_r"] += float(shares[2]) * 0.05 + float(mods.get("power_share", 0.0)) * 0.30
		for pk in mix.keys():
			mix[pk] = maxf(0.0, float(mix[pk]))
		var skill = {"jab": float(x.attrs.jab), "cross": float(x.attrs.cross),
			"hook": float(x.attrs.hook), "uppercut": float(x.attrs.uppercut)}
		var opp_mods: Dictionary = plan_mods[1 - side] if plan_mods.size() > 1 - side else {}
		var acc_base = 0.16 + float(x.attrs.dexterity) / 420.0 + float(x.attrs.accuracy if x.attrs.has("accuracy") else x.attrs.dexterity) / 900.0 \
			- float(y.attrs.guarding) / 650.0 - float(y.attrs.reflexes) / 900.0 \
			+ float(mods.get("accuracy", 0.0)) - float(opp_mods.get("def", 0.0)) * 0.0016
		for p in PUNCHES:
			var thrown = int(round(total_thrown * float(mix[p]) * rng.randf_range(0.7, 1.3)))
			if float(mix[p]) <= 0.015: thrown = 0
			var kind = String(p).split("_")[0]
			var acc = clampf(acc_base + (float(skill[kind]) - 60.0) / 500.0, 0.04, 0.52)
			var landed = 0
			for i in thrown:
				if rng.randf() < acc: landed += 1
			stats[p][0] = int(stats[p][0]) + landed
			stats[p][1] = int(stats[p][1]) + thrown

func _eff(b: Dictionary, stam: float) -> float:
	var fit = 0.75 + float(b.fitness) / 400.0
	var mor = 0.95 + float(b.morale) / 1000.0
	var conf = 0.97 + float(b.personality.confidence) / 2000.0
	var ped = 1.07 if bool(b.ped_using) else 1.0
	return float(overall(b)) * fit * mor * conf * ped * (0.55 + 0.45 * stam / 100.0)

func _foul_chance(b: Dictionary, tactic: Variant, ref_level: String = "") -> float:
	# uncommon: roughly 0.4%-1.6% per round depending on temper/discipline
	var plan = normalize_fightplan(tactic)
	var c = 0.004
	c += float(b.personality.temper) / 100.0 * 0.008
	c += float(b.personality.aggression) / 100.0 * 0.004
	c -= float(b.personality.discipline) / 100.0 * 0.006
	if String(plan.mentality) in ["Front Foot", "Relentless"]: c += 0.003
	if String(plan.clinch) == "Smother & Maul": c += 0.0025
	return clampf(c * ref_factor(ref_level), 0.0005, 0.035)

## Pick a commentary template not yet used in this fight (no repeated lines).
func _pick_template(f: Dictionary, templates: Array) -> String:
	var used: Array = f.get("commentary_used", [])
	var fresh: Array = []
	for t in templates:
		if not used.has(String(t)): fresh.append(String(t))
	if fresh.is_empty(): return ""
	var pick: String = fresh[rng.randi() % fresh.size()]
	used.append(pick)
	f["commentary_used"] = used
	return pick

func _fmt_line(t: String, a: Dictionary, b: Dictionary, w: Dictionary, l: Dictionary) -> String:
	return t.replace("{A}", String(a.name)).replace("{B}", String(b.name)) \
		.replace("{W}", String(w.name)).replace("{L}", String(l.name)) \
		.replace("{As}", surname_of(String(a.name))).replace("{Bs}", surname_of(String(b.name))) \
		.replace("{Ws}", surname_of(String(w.name))).replace("{Ls}", surname_of(String(l.name)))

## The referee's count. Returns rise_at (2-9), or counted_out at ten.
## Flash knockdowns: quick rise. Heavy damage / prior knockdowns: long count,
## wobbly legs, or he does not beat it. Chin, toughness, confidence, commitment = heart.
func _knockdown_count(f: Dictionary, down: Dictionary, dmg: float, hp: float, stam: float, prior_kd: int) -> Dictionary:
	var heart = float(down.attrs.chin) * 0.35 + float(down.attrs.toughness) * 0.35 \
		+ float(down.personality.confidence) * 0.15 + float(down.commitment) * 0.15
	var flash = dmg < 6.2 and hp > 34.0 and prior_kd == 0
	var severity = dmg * 1.85 + maxf(0.0, 42.0 - hp) * 0.16 + float(prior_kd) * 3.2 + maxf(0.0, 30.0 - stam) * 0.05
	var rise_prob = clampf(0.995 - maxf(0.0, severity - 10.0) * 0.026 + (heart - 60.0) * 0.004 \
		- maxf(0.0, 30.0 - hp) * 0.006, 0.20, 0.997)
	if flash: rise_prob = maxf(rise_prob, 0.97)
	# A strict referee counts a hurt man out sooner and waves off wobbly rises.
	rise_prob = clampf(rise_prob - (ref_factor(String(f.get("ref_sensitivity", ""))) - 1.0) * 0.06, 0.15, 0.995)
	var counted_out = rng.randf() > rise_prob
	var rise_at = 10
	if not counted_out:
		if flash:
			rise_at = rng.randi_range(2, 4)
		else:
			rise_at = clampi(int(round(2.0 + severity * 0.34 - (heart - 55.0) * 0.05 + rng.randf_range(-1.2, 1.2))), 2, 9)
	var wobbly = not counted_out and rise_at >= 8
	var seq: Array = []
	for n in range(1, rise_at + 1):
		seq.append(str(n))
	# Verdict wording rotates with each knockdown a man suffers, so a
	# fight with several counts never repeats the same sentence.
	var verdict = ""
	var vi = prior_kd % 3
	if counted_out:
		verdict = "TEN! %s is counted out, flat on his back. It is over!" % down.name
	elif flash:
		verdict = [
			"%s is up at %d, more embarrassed than hurt. A flash knockdown.",
			"%s springs up at %d and waves the referee away. Barely a mark on him.",
			"%s is on his feet at %d, gloves up, insisting he slipped.",
		][vi] % [down.name, rise_at]
	elif wobbly:
		verdict = [
			"%s hauls himself up at %d on unsteady legs. The referee looks hard into his eyes and lets it go on.",
			"%s drags himself upright at %d, legs betraying him. The referee gives him one long look and waves them back in.",
			"%s climbs to his feet at %d, swaying. His corner is screaming for him to hold.",
		][vi] % [down.name, rise_at]
	else:
		verdict = [
			"%s beats the count at %d and nods to the referee. He wants more.",
			"%s gets up at %d, shaking his head clear. He is not done yet.",
			"%s rises at %d and thumps his gloves together. The fight goes on.",
		][vi] % [down.name, rise_at]
	var entry = {"boxer_id": int(down.id), "name": String(down.name), "round": int(f.round),
		"rise_at": rise_at, "counted_out": counted_out, "flash": flash, "wobbly": wobbly,
		"sequence": seq, "verdict": verdict, "heart": int(round(heart))}
	var clog: Array = f.get("count_log", [])
	clog.append(entry)
	f["count_log"] = clog
	f["last_count"] = entry
	return entry

## Rich, specific, non-repeating round commentary from what actually happened:
## damage, punch stats this round, tactics, body work, swelling, momentum, corner.
func _round_commentary(f: Dictionary, a: Dictionary, b: Dictionary, ctx: Dictionary) -> String:
	var dmg_b = float(ctx.dmg_to_b); var dmg_a = float(ctx.dmg_to_a)
	var w = a if dmg_b >= dmg_a else b
	var l = b if dmg_b >= dmg_a else a
	var diff = absf(dmg_b - dmg_a)
	var parts: Array = []
	var main_t = ""
	if String(ctx.tactic_w) == "Body Attack" and diff > 1.2:
		main_t = _pick_template(f, [
			"{W} digs to the body again and again, and {Ls}'s elbows are dropping to protect his ribs.",
			"Sickening body work from {W}. You can hear the thud of those hooks downstairs.",
			"{W} invests downstairs all round. {L} is breathing through his mouth now.",
			"Every time {L} steps in, {W} rips a hook into the midsection. That is money in the bank for the late rounds.",
			"{Ws}'s body attack is slowing {Ls}'s feet. The spring has gone from his step.",
			"A left hook to the liver from {W} folds {L} for a moment. He survives, but he felt that."])
	elif String(ctx.tactic_w) == "Outside" or (int(ctx.jab_w) >= 6 and diff > 1.0):
		main_t = _pick_template(f, [
			"{W} controls the distance behind a piston jab, spearing {L} every time he tries to close the gap.",
			"Beautiful jab work from {W}. {L} is being kept on the end of it, reaching and falling short.",
			"{Ws}'s jab snaps {Ls}'s head back repeatedly. Textbook outside boxing.",
			"{W} boxes off the back foot, touching {L} with the jab and pivoting away before the reply comes.",
			"The jab is a rangefinder and a weapon for {W}. {Ls}'s face is reddening under it.",
			"{L} cannot get past the jab. {W} is fencing with him, and winning every exchange."])
	elif String(ctx.tactic_w) == "Counter":
		main_t = _pick_template(f, [
			"{W} waits, slips, and counters with a cracking right hand over the top. {L} felt that one.",
			"Patient counterpunching from {W}. Every {Ls} mistake is being punished.",
			"{L} lunges in and {W} makes him pay with a short counter hook inside.",
			"{W} is setting traps now, inviting {L} forward and timing him coming in.",
			"A slip and a counter uppercut from {W} buckles {Ls}'s knees for a split second.",
			"{Ws}'s timing is exquisite. {L} is punching at shadows and eating counters."])
	elif String(ctx.tactic_w) == "Pressure" or String(ctx.tactic_w) == "All-Out Pace":
		main_t = _pick_template(f, [
			"{W} marches {L} down, cutting the ring off and letting both hands go against the ropes.",
			"Relentless pressure from {W}. {L} has nowhere to breathe.",
			"{W} swarms all over {L}, hooks flying from both sides. The crowd is on its feet.",
			"{L} is being walked backwards and mauled. {Ws}'s engine is relentless.",
			"Phone-box fighting, and {W} is winning it, outworking {L} at close quarters.",
			"{W} throws in bunches and {L} can only cover up and ride out the storm."])
	elif String(ctx.tactic_l) == "Cover Up":
		main_t = _pick_template(f, [
			"{L} shells up behind a high guard while {W} bangs away at arms and gloves, hunting a gap.",
			"{W} works around the guard, splitting it with uppercuts. {L} is in survival mode.",
			"One-way traffic. {L} covers up and {W} tees off, patient and spiteful.",
			"{Ls}'s guard is holding, barely, but he is offering nothing back. {W} banks the round easily.",
			"{W} feints, draws the guard up, and digs underneath. Smart, cruel work."])
	elif diff > 3.2:
		main_t = _pick_template(f, [
			"A dominant round for {W}. {L} is being outclassed in every department right now.",
			"{W} cannot miss. Clean shots land in clusters and {L} is hanging on for the bell.",
			"That was a beating. {W} landed at will and {Ls}'s corner is shouting instructions he cannot follow.",
			"{W} hurts {L} twice in the round and pours it on. The referee watches closely.",
			"Total control from {W}, who is picking {L} apart with spiteful accuracy.",
			"{L} is brave, but bravery is all he has left in this round. {W} is levels above."])
	elif diff > 1.4:
		main_t = _pick_template(f, [
			"{W} edges a competitive round, landing the cleaner, heavier work.",
			"Good exchanges, but {Ws}'s shots carry more authority. {L} nods, acknowledging a good one.",
			"{W} takes the round behind sharper combinations. {L} has moments, just not enough of them.",
			"A quality round. {W} finishes stronger and steals it in the final thirty seconds.",
			"{L} starts well, then {W} adjusts and takes over down the stretch.",
			"{W} outlands {L} in the pocket. Neither man is giving an inch."])
	else:
		main_t = _pick_template(f, [
			"A tight, tactical round. Little between them, both men feinting for an opening.",
			"Chess at high speed. {A} and {B} cancel each other out, neither willing to blink first.",
			"A cagey round, fought at range. The judges will have to split hairs here.",
			"Both men have their moments in a round that could go either way.",
			"Measured work from both. The crowd wants more, but neither corner is complaining.",
			"A feeling-out round, jabs probing, respect on both sides.",
			"Scrappy and close. Heads come together, the referee separates them, and they go again."])
	if main_t != "": parts.append(_fmt_line(main_t, a, b, w, l))
	# factual punch-stat detail for the round
	var stat_t = _pick_template(f, [
		"CompuCanvas has {W} landing {WL} of {WT} this round against {LL} of {LT} for {L}.",
		"The numbers tell the story: {WL} landed for {W}, {LL} for {L}.",
		"{W} outlanded {L} {WL} to {LL} in the round.",
		"Punch stats for the round: {W} {WL}/{WT}, {L} {LL}/{LT}."])
	if stat_t != "":
		parts.append(_fmt_line(stat_t, a, b, w, l).replace("{WL}", str(int(ctx.landed_w))) \
			.replace("{WT}", str(int(ctx.thrown_w))).replace("{LL}", str(int(ctx.landed_l))) \
			.replace("{LT}", str(int(ctx.thrown_l))))
	# conditional colour: swelling, fatigue, momentum, crowd, corner
	var extra_t = ""
	var inj_l: Array = ctx.inj_l
	if not inj_l.is_empty() and rng.randf() < 0.75:
		extra_t = _pick_template(f, [
			"There is swelling building on {Ls} now: %s, and his corner works on it frantically between rounds." % ", ".join(inj_l),
			"{Ls}'s face is marking up badly (%s), and the doctor takes a look at the bell." % ", ".join(inj_l),
			"Damage is written on {Ls}: %s, and every clean shot makes it worse." % ", ".join(inj_l)])
	elif float(ctx.stam_l) < 32.0:
		extra_t = _pick_template(f, [
			"{Ls}'s legs look heavy. His corner begs him to hold his feet and punch with {W}.",
			"Fatigue is setting in for {L}. His hands are dropping and {W} knows it.",
			"{L} is running on fumes, mouth open, gloves low. Dangerous territory.",
			"The tank is emptying for {L}. His corner tells him to survive this round and steal the next."])
	elif float(ctx.momentum_swing) > 6.0:
		extra_t = _pick_template(f, [
			"The momentum has swung violently. The crowd senses a finish and roars {W} forward.",
			"A huge momentum shift. {Ls}'s corner is screaming for him to hold and clear his head.",
			"You can feel the fight turning. {W} smells blood now."])
	elif int(f.round) >= int(f.rounds_total) - 2 and int(f.rounds_total) >= 8:
		extra_t = _pick_template(f, [
			"Championship rounds. Both corners tell their man the fight is there to be won.",
			"Into the deep water now. This is where titles are won and lost.",
			"The final stretch, and neither man can afford to coast. The crowd rises."])
	elif rng.randf() < 0.45:
		extra_t = _pick_template(f, [
			"{Ls}'s corner: \"Double the jab, then step off. Stop admiring your work.\"",
			"In {Ws}'s corner they are calm: \"Same again. He has no answer for it.\"",
			"The crowd chants for {W} as the bell goes. He raises a glove in acknowledgement.",
			"{L} spits blood into the bucket and stares across the ring. He is not done yet.",
			"Both men touch gloves at the bell. Respect, but no mercy coming."])
	if extra_t != "": parts.append(_fmt_line(extra_t, a, b, w, l))
	# Template pools can run dry in a one-sided fight. Factual fallback
	# lines keep every round called, unique by round and numbers.
	if parts.size() < 2:
		parts.append("Round %d belongs to %s on the cards in most eyes, %d clean shots landed against %d for %s in a one-sided spell." % [
			int(f.round), String(w.name), int(ctx.landed_w), int(ctx.landed_l), String(l.name)])
	if parts.size() < 2:
		parts.append("In round %d %s keeps his shape behind the jab while %s, down %d clean shots to %d, looks for a way inside and finds the door closed again." % [
			int(f.round), String(w.name), String(l.name), int(ctx.landed_l), int(ctx.landed_w)])
	return " ".join(parts)

func fight_round(f: Dictionary, tactic_a: Variant, tactic_b: Variant) -> String:
	if f.done: return ""
	var a = by_id(f.a); var b = by_id(f.b)
	var plan_a = normalize_fightplan(tactic_a)
	var plan_b = normalize_fightplan(tactic_b)
	f["plan_a"] = plan_a; f["plan_b"] = plan_b
	if not bool(f.get("fast", false)):
		(f.get("plan_history", []) as Array).append({"round": int(f.round) + 1, "a": plan_a.duplicate(true), "b": plan_b.duplicate(true)})
	var pre_snapshot = {"hp_a": float(f.hp_a), "hp_b": float(f.hp_b), "stam_a": float(f.stam_a), "stam_b": float(f.stam_b),
		"body_a": float(f.body_a), "body_b": float(f.body_b), "kd_a": int(f.kd_a), "kd_b": int(f.kd_b),
		"fouls_a": int(f.fouls_a), "fouls_b": int(f.fouls_b),
		"stats_a": (f.stats_a as Dictionary).duplicate(true), "stats_b": (f.stats_b as Dictionary).duplicate(true)}
	f.round += 1
	f["kd_round_a"] = 0; f["kd_round_b"] = 0
	var pair = _plan_pair_mods(f, a, b, plan_a, plan_b)
	var ma: Dictionary = pair[0]; var mb: Dictionary = pair[1]
	var range_info: Dictionary = pair[2]
	f["last_range_shares"] = range_info.shares
	f["last_control_a"] = float(range_info.control_a)
	f["last_control_b"] = float(range_info.control_b)
	var edge = style_edge(a, b)
	# Landed quality: offence vs defence, every stat in the mix.
	var qual_a = _offence(a, f.stam_a) - _defence_score(b, f.stam_b) + ma.atk - mb.def * 0.7 + edge + rng.randf_range(-6.5, 6.5)
	var qual_b = _offence(b, f.stam_b) - _defence_score(a, f.stam_a) + mb.atk - ma.def * 0.7 - edge + rng.randf_range(-6.5, 6.5)
	# Judging metric: clean work, volume, jab control, defence. A slick
	# decision merchant banks rounds without hurting anyone.
	var work_a = qual_a * 1.15 + _at(a, "aggression") * 0.045 + _at(a, "jab") * 0.05 + _at(a, "hand_speed", _at(a, "speed")) * 0.03 + (float(ma.volume) - 1.0) * 3.0 + (float(ma.range_control) - 0.5) * 4.0
	var work_b = qual_b * 1.15 + _at(b, "aggression") * 0.045 + _at(b, "jab") * 0.05 + _at(b, "hand_speed", _at(b, "speed")) * 0.03 + (float(mb.volume) - 1.0) * 3.0 + (float(mb.range_control) - 0.5) * 4.0
	var bk_mult = 1.38 if bool(f.get("bare_knuckle", false)) else 1.0 # no gloves: every shot cuts and concusses more
	var div_mult = 0.95 + float(int(f.get("div", a.div))) * 0.005 # heavyweights hit harder, flyweights go rounds
	if String(a.get("gender", "M")) == "F": div_mult *= 0.80
	var dmg_to_b = _round_damage(a, b, qual_a, f.hp_b, f.stam_b, ma, div_mult * bk_mult) * float(ma.damage_mult)
	var dmg_to_a = _round_damage(b, a, qual_b, f.hp_a, f.stam_a, mb, div_mult * bk_mult) * float(mb.damage_mult)
	# Points fighting late: a man ahead on the cards with ring IQ boxes
	# safe, dealing and taking less. Survival: a hurt, clever defender
	# clinches and spoils instead of trading.
	if int(f.round) >= int(f.rounds_total) - 2 and int(f.rounds_total) >= 8:
		if int(f.score_a) > int(f.score_b) + 2 and _at(a, "ring_iq") >= 68: dmg_to_b *= 0.72; dmg_to_a *= 0.78
		if int(f.score_b) > int(f.score_a) + 2 and _at(b, "ring_iq") >= 68: dmg_to_a *= 0.72; dmg_to_b *= 0.78
	if f.hp_b < 34.0 and _defence_score(b, f.stam_b) > 66.0: dmg_to_b *= 0.80
	if f.hp_a < 34.0 and _defence_score(a, f.stam_a) > 66.0: dmg_to_a *= 0.80
	f["work_a"] = work_a; f["work_b"] = work_b
	f.body_b += dmg_to_b * ma.body; f.body_a += dmg_to_a * mb.body
	f.hp_b -= dmg_to_b; f.hp_a -= dmg_to_a
	var drain_a = 5.2 * ma.drain + _at(a, "aggression") * 0.022 + f.body_a * 0.045 + dmg_to_a * 0.16 - float(ma.clinch_amount) * 1.15 + float(mb.clinch_amount) * 0.75
	var drain_b = 5.2 * mb.drain + _at(b, "aggression") * 0.022 + f.body_b * 0.045 + dmg_to_b * 0.16 - float(mb.clinch_amount) * 1.15 + float(ma.clinch_amount) * 0.75
	f.stam_a = clampf(f.stam_a - drain_a + _at(a, "stamina") * 0.052, 0.0, 100.0)
	f.stam_b = clampf(f.stam_b - drain_b + _at(b, "stamina") * 0.052, 0.0, 100.0)
	# Corner work between rounds: a man not badly hurt recovers a little.
	if f.hp_a > 30.0: f.hp_a = minf(_durability(a), f.hp_a + 0.3)
	if f.hp_b > 30.0: f.hp_b = minf(_durability(b), f.hp_b + 0.3)
	var fast = bool(f.get("fast", false))
	var pre_tot_a = [0, 0] if fast else punch_totals(f.stats_a)
	var pre_tot_b = [0, 0] if fast else punch_totals(f.stats_b)
	var pre_jab_a = 0 if fast else int(f.stats_a.jab_l[0]) + int(f.stats_a.jab_r[0])
	var pre_jab_b = 0 if fast else int(f.stats_b.jab_l[0]) + int(f.stats_b.jab_r[0])
	var kd_b = rng.randf() < _kd_chance(a, b, qual_a, dmg_to_b, f.hp_b, f.stam_b, ma)
	var kd_a = rng.randf() < _kd_chance(b, a, qual_b, dmg_to_a, f.hp_a, f.stam_a, mb)
	var kd_texts: Array = []
	# knockdowns with the referee's count (both men can go down)
	for ev in [[kd_b, a, b, dmg_to_b, "b"], [kd_a, b, a, dmg_to_a, "a"]]:
		if not bool(ev[0]): continue
		var scorer: Dictionary = ev[1]; var down: Dictionary = ev[2]
		var side = String(ev[4])
		var prior = int(f.kd_b) if side == "b" else int(f.kd_a)
		if side == "b": f.kd_b += 1; f["kd_round_b"] = int(f.kd_round_b) + 1
		else: f.kd_a += 1; f["kd_round_a"] = int(f.kd_round_a) + 1
		var hp_down = float(f.hp_b) if side == "b" else float(f.hp_a)
		var stam_down = float(f.stam_b) if side == "b" else float(f.stam_a)
		var count = _knockdown_count(f, down, float(ev[3]), hp_down, stam_down, prior)
		var shots = ["a thunderous right hand", "a short left hook on the inside", "a counter uppercut through the guard",
			"a straight shot down the pipe", "a looping overhand that lands flush", "a body shot that folds him"]
		var shot = shots[rng.randi() % shots.size()]
		var drop_t = _pick_template(f, [
			"DOWN GOES {L}! {W} floors him with {SHOT}!",
			"{W} DROPS {L} with {SHOT}! The crowd explodes!",
			"HE'S DOWN! {SHOTC} from {W} puts {L} on the canvas!",
			"{L} hits the deck from {SHOT}! {W} walks to a neutral corner as the count begins."])
		if drop_t == "": drop_t = "DOWN GOES {L}! {W} floors him with {SHOT}!"
		if not fast:
			kd_texts.append(_fmt_line(drop_t, a, b, scorer, down).replace("{SHOTC}", shot.capitalize()).replace("{SHOT}", shot))
			# Name, round and knockdown number keep the count line unique
			# when two counts in one fight reach the same number.
			var kd_no = ["first", "second", "third", "fourth", "fifth"][mini(prior, 4)]
			kd_texts.append("%s hears his %s count of the fight in round %d: %s." % [down.name, kd_no, int(f.round), "... ".join(count.sequence)])
			kd_texts.append(String(count.verdict))
		if bool(count.flash):
			if side == "b": f.hp_b -= 2.0
			else: f.hp_a -= 2.0
		else:
			if side == "b": f.hp_b -= 5.0
			else: f.hp_a -= 5.0
		if bool(count.wobbly):
			if side == "b": f.stam_b = clampf(f.stam_b - 12.0, 0.0, 100.0)
			else: f.stam_a = clampf(f.stam_a - 12.0, 0.0, 100.0)
		if bool(count.counted_out) and not f.done:
			f.done = true; f.winner = scorer.id; f.method = "KO"; f["count_out"] = true
		elif bool(f.get("three_kd_rule", true)) and int(f.get("kd_round_" + side, 0)) >= 3 and not f.done:
			f.done = true; f.winner = scorer.id; f.method = "TKO"
			kd_texts.append("Three knockdowns in the round! The referee waves it off under the three-knockdown rule.")
	if not fast:
		_gen_punch_stats(f, a, b, dmg_to_b, dmg_to_a, plan_a, plan_b, [ma, mb])
		_update_fight_injuries(f, dmg_to_a, dmg_to_b)
	var tot_a = [0, 0] if fast else punch_totals(f.stats_a)
	var tot_b = [0, 0] if fast else punch_totals(f.stats_b)
	var landed_a = int(tot_a[0]) - int(pre_tot_a[0]); var thrown_a = int(tot_a[1]) - int(pre_tot_a[1])
	var landed_b = int(tot_b[0]) - int(pre_tot_b[0]); var thrown_b = int(tot_b[1]) - int(pre_tot_b[1])
	var jab_a = 0 if fast else int(f.stats_a.jab_l[0]) + int(f.stats_a.jab_r[0]) - pre_jab_a
	var jab_b = 0 if fast else int(f.stats_b.jab_l[0]) + int(f.stats_b.jab_r[0]) - pre_jab_b
	var old_momentum = float(f.get("momentum", 0.0))
	f["momentum"] = clampf(old_momentum * 0.6 + (dmg_to_b - dmg_to_a), -20.0, 20.0)
	var a_winning = dmg_to_b >= dmg_to_a
	var ctx = {"dmg_to_a": dmg_to_a, "dmg_to_b": dmg_to_b,
		"tactic_w": String(plan_a.name) if a_winning else String(plan_b.name), "tactic_l": String(plan_b.name) if a_winning else String(plan_a.name),
		"landed_w": landed_a if a_winning else landed_b, "thrown_w": thrown_a if a_winning else thrown_b,
		"landed_l": landed_b if a_winning else landed_a, "thrown_l": thrown_b if a_winning else thrown_a,
		"jab_w": jab_a if a_winning else jab_b,
		"inj_l": f.injuries_b if a_winning else f.injuries_a,
		"stam_l": float(f.stam_b) if a_winning else float(f.stam_a),
		"momentum_swing": absf(float(f.momentum) - old_momentum)}
	var text = ""
	if fast:
		text = ""
	elif f.done and not kd_texts.is_empty():
		var closer = _pick_template(f, [
			"The arena is in uproar. What a finish.",
			"Medics are in the ring as the winner celebrates on the ropes.",
			"A brutal, conclusive ending. There was no getting up from that.",
			"The crowd is stunned into silence, then erupts."])
		text = " ".join(kd_texts) + (" " + closer if closer != "" else "")
	else:
		text = _round_commentary(f, a, b, ctx)
		if not kd_texts.is_empty():
			text = " ".join(kd_texts) + " " + text
	# Three judges with named tastes: damage, aggression and clean
	# punching can honestly split a close round in different directions.
	var acc_a = float(landed_a) / float(maxi(1, thrown_a))
	var acc_b = float(landed_b) / float(maxi(1, thrown_b))
	var profiles: Array = f.get("judge_profiles", [{"taste": "Damage"}, {"taste": "Aggression"}, {"taste": "Clean punching"}])
	for j in 3:
		var taste = String((profiles[j] as Dictionary).get("taste", "Damage")) if j < profiles.size() else "Damage"
		var judge_work_a = work_a
		var judge_work_b = work_b
		match taste:
			"Damage":
				judge_work_a += dmg_to_b * 0.85
				judge_work_b += dmg_to_a * 0.85
			"Aggression":
				judge_work_a += float(thrown_a) * 0.075 + float(ma.range_control) * 2.0
				judge_work_b += float(thrown_b) * 0.075 + float(mb.range_control) * 2.0
			"Clean punching":
				judge_work_a += acc_a * 9.0 + float(jab_a) * 0.28
				judge_work_b += acc_b * 9.0 + float(jab_b) * 0.28
		var ja = 10
		var jb = 10
		if kd_b and not kd_a: ja = 10; jb = 8
		elif kd_a and not kd_b: jb = 10; ja = 8
		elif kd_a and kd_b: ja = 9; jb = 9
		elif judge_work_a > judge_work_b + 1.1: ja = 10; jb = 9
		elif judge_work_b > judge_work_a + 1.1: jb = 10; ja = 9
		var close = absf(judge_work_a - judge_work_b) <= 4.2 and not kd_a and not kd_b
		if close and int(f.get("bias_id", -1)) != -1 and rng.randf() < 0.45:
			if int(f.bias_id) == int(a.id) and ja == 9: ja = 10; jb = 9
			elif int(f.bias_id) == int(b.id) and jb == 9: jb = 10; ja = 9
		elif close and rng.randf() < 0.06:
			ja = 10; jb = 10
		f.judges[j].append([ja, jb])
	_recalc_scores(f)
	# fouls, DQs and accidental clashes (uncommon)
	var foul_names = ["a low blow", "a deliberate headbutt", "hitting after the bell", "rabbit punches", "holding and hitting"]
	for side in 2:
		var offender = a if side == 0 else b
		var victim = b if side == 0 else a
		var tactic = plan_a if side == 0 else plan_b
		if rng.randf() < _foul_chance(offender, tactic, String(f.get("ref_sensitivity", ""))):
			var fname = foul_names[rng.randi() % foul_names.size()]
			if side == 0: f.fouls_a += 1
			else: f.fouls_b += 1
			var count = int(f.fouls_a) if side == 0 else int(f.fouls_b)
			var ref_lvl = String(f.get("ref_sensitivity", "Standard"))
			var dq_at = 2 if ref_lvl == "Strict" else (4 if ref_lvl == "Lenient" else 3)
			if count >= dq_at or rng.randf() < 0.08 * ref_factor(ref_lvl):
				if not f.done:
					f.done = true; f.winner = victim.id; f.method = "DQ"
				text += " %s is disqualified for %s! The crowd boos as %s's hand is raised." % [offender.name, fname, victim.name]
			elif count >= (1 if String(f.get("ref_sensitivity", "Standard")) == "Strict" else 2):
				if side == 0: f.deductions_a += 1
				else: f.deductions_b += 1
				_recalc_scores(f)
				text += " Point deducted from %s for %s. His corner is furious." % [offender.name, fname]
			else:
				text += " The referee warns %s for %s. One more and points come off." % [offender.name, fname]
			set_opinion(victim, offender.id, opinion_of(victim, offender.id) - 1)
	if not f.done and rng.randf() < 0.004 * (2.6 if bool(f.get("bare_knuckle", false)) else 1.0) * ref_factor(String(f.get("ref_sensitivity", ""))):
		if f.round <= 4:
			f.done = true; f.winner = -1; f.method = "NC"
			text += " Accidental head clash opens a bad cut. The doctor waves it off: no contest."
		else:
			f.done = true
			var dec = _judges_decision(f)
			f.winner = a.id if dec > 0 else (b.id if dec < 0 else -1)
			f.method = "Technical Decision" if f.winner != -1 else "Technical Draw"
			text += " A cut from an accidental clash ends it early. We go to the cards."
	# Referee stoppage: badly hurt, taking clean shots, offering little back.
	if not f.done and f.round >= 2:
		var stop_hp = lerpf(34.0, 14.0, float(f.get("ref_injury_tolerance", 0.58)))
		if f.hp_b < stop_hp and dmg_to_b > 4.6 and work_b < work_a - 6.0 and rng.randf() < 0.38 * ref_factor(String(f.get("ref_sensitivity", ""))):
			f.done = true; f.winner = a.id; f.method = "TKO"
			text += " The referee steps in! %s was taking clean shots and offering nothing back. %s wins by stoppage." % [b.name, a.name]
		elif f.hp_a < stop_hp and dmg_to_a > 4.6 and work_a < work_b - 6.0 and rng.randf() < 0.38 * ref_factor(String(f.get("ref_sensitivity", ""))):
			f.done = true; f.winner = b.id; f.method = "TKO"
			text += " The referee steps in! %s was taking clean shots and offering nothing back. %s wins by stoppage." % [a.name, b.name]
	# RTD is rare in real boxing: a beaten, exhausted man whose corner
	# has seen enough, not a routine ending.
	if not f.done and f.round >= 4 and f.round < f.rounds_total:
		var rtd_b = f.hp_b < 9.0 or (f.hp_b < 15.0 and f.stam_b < 6.0)
		var rtd_a = f.hp_a < 9.0 or (f.hp_a < 15.0 and f.stam_a < 6.0)
		if rtd_b and rng.randf() < 0.07 * ref_factor(String(f.get("ref_sensitivity", ""))):
			f.done = true; f.winner = a.id; f.method = "RTD"
			text += " %s's corner waves it off on the stool after round %d. He protested, but his corner had seen enough." % [b.name, f.round]
		elif rtd_a and rng.randf() < 0.07 * ref_factor(String(f.get("ref_sensitivity", ""))):
			f.done = true; f.winner = b.id; f.method = "RTD"
			text += " %s's corner waves it off on the stool after round %d. He protested, but his corner had seen enough." % [a.name, f.round]
	var line = "R%d: %s" % [f.round, text]
	f.log.append(line)
	if not f.done:
		if f.hp_b <= 0.0:
			f.done = true; f.winner = a.id; f.method = "KO" if f.hp_b <= -6.0 else "TKO"
		elif f.hp_a <= 0.0:
			f.done = true; f.winner = b.id; f.method = "KO" if f.hp_a <= -6.0 else "TKO"
		elif f.round >= f.rounds_total:
			f.done = true
			var dec2 = _judges_decision(f)
			if dec2 > 0: f.winner = a.id; f.method = _decision_name(f, 1)
			elif dec2 < 0: f.winner = b.id; f.method = _decision_name(f, -1)
			else: f.winner = -1; f.method = _decision_name(f, 0)
	var summary = {"round": int(f.round), "pre": pre_snapshot,
		"hp_a": float(f.hp_a), "hp_b": float(f.hp_b), "stam_a": float(f.stam_a), "stam_b": float(f.stam_b),
		"body_a": float(f.body_a), "body_b": float(f.body_b),
		"dmg_to_a": dmg_to_a, "dmg_to_b": dmg_to_b,
		"body_to_a": dmg_to_a * float(mb.body), "body_to_b": dmg_to_b * float(ma.body),
		"landed_a": landed_a, "thrown_a": thrown_a, "landed_b": landed_b, "thrown_b": thrown_b,
		"jab_a": jab_a, "jab_b": jab_b, "work_a": work_a, "work_b": work_b,
		"range_shares": range_info.shares, "control_a": float(range_info.control_a), "control_b": float(range_info.control_b),
		"plan_a": plan_a.duplicate(true), "plan_b": plan_b.duplicate(true),
		"state_a": String(ma.get("state", "primary")), "state_b": String(mb.get("state", "primary")),
		"kd_a": int(f.kd_round_a), "kd_b": int(f.kd_round_b),
		"fouls_a": int(f.fouls_a) - int(pre_snapshot.fouls_a), "fouls_b": int(f.fouls_b) - int(pre_snapshot.fouls_b),
		"stats_a": (f.stats_a as Dictionary).duplicate(true), "stats_b": (f.stats_b as Dictionary).duplicate(true),
		"injuries_a": (f.injuries_a as Array).duplicate(), "injuries_b": (f.injuries_b as Array).duplicate(),
		"text": text}
	summary["events"] = _round_events(f, a, b, summary)
	f["last_round"] = summary
	if not bool(f.get("fast", false)):
		(f.get("round_summaries", []) as Array).append(summary)
	return line


func _recalc_scores(f: Dictionary) -> void:
	var ta = 0
	var tb = 0
	for j in 3:
		for r in f.judges[j]:
			ta += int(r[0]); tb += int(r[1])
	f.score_a = int(round(float(ta) / 3.0)) - int(f.deductions_a)
	f.score_b = int(round(float(tb) / 3.0)) - int(f.deductions_b)

func judge_totals(f: Dictionary) -> Array:
	var out: Array = []
	for j in 3: # judge tendencies: judge 0 hometown-leaning, 1 rewards aggression, 2 strict technician
		var ta = -int(f.deductions_a)
		var tb = -int(f.deductions_b)
		for r in f.judges[j]:
			ta += int(r[0]); tb += int(r[1])
		out.append([ta, tb])
	return out

func _judges_decision(f: Dictionary) -> int:
	var cards_a = 0
	var cards_b = 0
	for t in judge_totals(f):
		if int(t[0]) > int(t[1]): cards_a += 1
		elif int(t[1]) > int(t[0]): cards_b += 1
	if cards_a > cards_b: return 1
	if cards_b > cards_a: return -1
	return 0

func _decision_name(f: Dictionary, side: int) -> String:
	var cards_a = 0
	var cards_b = 0
	var even = 0
	for t in judge_totals(f):
		if int(t[0]) > int(t[1]): cards_a += 1
		elif int(t[1]) > int(t[0]): cards_b += 1
		else: even += 1
	if side == 0:
		if even == 3: return "Unanimous Draw"
		return "Split Draw" if cards_a > 0 and cards_b > 0 else "Majority Draw"
	var win_cards = cards_a if side > 0 else cards_b
	var lose_cards = cards_b if side > 0 else cards_a
	# PTS: referee's decision, only short early-career bouts, and rare.
	# Eight rounds and up always go to the judges: UD/SD/MD.
	if int(f.get("rounds_total", 12)) <= 6 and win_cards == 3:
		var fa = by_id(int(f.get("a", -1)))
		var fb = by_id(int(f.get("b", -1)))
		var early = (fa.is_empty() or total_fights(fa) < 8) and (fb.is_empty() or total_fights(fb) < 8)
		if early and rng.randf() < 0.22: return "Points"
	if win_cards == 3: return "Unanimous Decision"
	if lose_cards == 1: return "Split Decision"
	return "Majority Decision"

func _update_fight_injuries(f: Dictionary, dmg_to_a: float, dmg_to_b: float) -> void:
	var spots = ["Jaw", "Lip", "Brow", "Cheek", "Nose", "Eye"]
	for side in 2:
		var dmg = dmg_to_a if side == 0 else dmg_to_b
		var list: Array = f.injuries_a if side == 0 else f.injuries_b
		if dmg > 4.4 and rng.randf() < 0.26:
			var spot = spots[rng.randi() % spots.size()]
			var sev = "significant" if dmg > 6.5 or rng.randf() < 0.3 else "minor"
			var entry = "%s (%s swelling)" % [spot, sev]
			var replaced = false
			for i in list.size():
				if String(list[i]).begins_with(spot):
					if sev == "significant": list[i] = entry
					replaced = true
			if not replaced and list.size() < 3: list.append(entry)

func corner_health(f: Dictionary, side: int) -> Dictionary:
	var hp = float(f.hp_a) if side == 0 else float(f.hp_b)
	var stam = float(f.stam_a) if side == 0 else float(f.stam_b)
	var body = float(f.body_a) if side == 0 else float(f.body_b)
	var cut_bonus = 0
	var fb = by_id(int(f.get("a", -1)) if side == 0 else int(f.get("b", -1)))
	if not fb.is_empty(): cut_bonus = int(int(fb.get("cutman", 50)) / 25) + (int(staff.get("cutman", 1)) * 2 if bool(fb.get("mine", false)) else 0)
	return {"consciousness": clampi(int(round(hp)) + cut_bonus, 0, 100),
		"core": clampi(int(round(100.0 - body * 1.6 - (100.0 - hp) * 0.25)), 0, 100),
		"energy": clampi(int(round(stam)), 0, 100)}

func _record_history(x: Dictionary, opp: Dictionary, result: String, method: String, rnd: int, title: bool, extra: Dictionary = {}) -> void:
	# BoxRec-style row: opponent record as it stood on fight night, result
	# badge data, rounds, venue, belts, scores, purse, referee.
	var row = {"opp_id": opp.id, "opp_name": opp.name, "opp_nation": String(opp.nation),
		"opp_w": int(extra.get("opp_w", opp.wins)), "opp_l": int(extra.get("opp_l", opp.losses)),
		"opp_d": int(extra.get("opp_d", opp.draws)),
		"result": result, "method": method, "round": rnd,
		"rounds_total": int(extra.get("rounds_total", rnd)),
		"week": week, "year": year, "title": title, "div": DIVISIONS[x.div],
		"venue": String(extra.get("venue", "")), "belts": extra.get("belts", []),
		"purse": int(extra.get("purse", 0)), "scores": String(extra.get("scores", "")),
		"referee": String(extra.get("referee", "")), "stars": int(extra.get("stars", 0)), "stars_preview": int(extra.get("stars_preview", extra.get("stars", 0))),
		"weight_kg": float(extra.get("weight_kg", x.get("weight_kg", 0.0))),
		"opp_weight_kg": float(extra.get("opp_weight_kg", opp.get("weight_kg", 0.0))),
		"venue_city": String(extra.get("venue_city", "")), "notes": String(extra.get("notes", "")),
		"uid": int(extra.get("uid", 0)), "exhibition": bool(extra.get("exhibition", false)),
		"opp_ovr": int(extra.get("opp_ovr", overall(opp))),
		"opp_champion": bool(extra.get("opp_champion", is_champion(opp))),
		"opp_former_champion": bool(extra.get("opp_former_champion", bool(opp.get("former_champion", false)))),
		"opp_title_wins": int(extra.get("opp_title_wins", _title_wins_of(opp))),
		"opp_journeyman": bool(extra.get("opp_journeyman", is_generated_journeyman(opp)))}
	x.history.append(row)
	if x.history.size() > 140: x.history = x.history.slice(x.history.size() - 140)

## Result badge like BoxRec: W-KO, L-TKO, W-UD, W-PTS, D, NC.
static func result_badge(h: Dictionary) -> String:
	var result = String(h.get("result", ""))
	var method = String(h.get("method", ""))
	if result == "NC" or method.begins_with("NC"): return "NC"
	if result == "D": return "D-" + method.replace(" Draw", "").replace("Technical ", "Tech ") if method != "" else "D"
	var m = method
	match method:
		"Decision": m = "PTS"
		"Unanimous Decision": m = "UD"
		"Split Decision": m = "SD"
		"Majority Decision": m = "MD"
		"Technical Decision": m = "TD"
		"Points": m = "PTS"
	return result + "-" + m

func _strip_title(b: Dictionary, reason: String) -> void:
	var held = held_titles(b)
	if held.is_empty(): return
	var labels: Array = []
	for title in held:
		labels.append("%s %s" % [DIVISIONS[int(title[0]) % 100], belt_label(String(title[1]), b)])
	add_news("%s is stripped of the title(s) %s (%s)." % [b.name, ", ".join(labels), reason])
	for title in held:
		_remove_belt(b, String(title[1]), int(title[0]))
		_elevate(int(title[0]), String(title[1]), b.id)
	sync_belt_list(b)

## --- v3.1h: minor belts never gatekeep the world level -------------
## Regional/Intercontinental (and circuit) champions who reach world
## level automatically vacate: winning a world belt, entering the world
## top 10, or graduating to the World circuit. The belt passes to the
## next eligible man below that level. Title history/accolades stay.
func _fresh_rank(b: Dictionary) -> int:
	# rank_of caches per week; after a fight the points have moved, so
	# count directly when deciding whether a man just entered the top 10.
	var mine_pts = boxrec_points(b) if boxrec_ratings() else float(b.points)
	var rank = 1
	_ensure_index()
	for o in _div_index.get(int(b.div), []):
		if o.div == b.div and not o.retired and o.id != b.id and String(o.get("gender", "M")) == String(b.get("gender", "M")):
			var pts = boxrec_points(o) if boxrec_ratings() else float(o.points)
			if boxrec_ratings() and is_rated(o) and not is_rated(b): rank += 1
			elif pts > mine_pts and not (boxrec_ratings() and is_rated(b) and not is_rated(o)): rank += 1
	return rank

func _at_world_level(b: Dictionary) -> bool:
	return is_champion(b) or circuit_of(b) >= 3 or _fresh_rank(b) <= 10

func _minor_eligible(cand: Dictionary) -> bool:
	return not cand.retired and int(cand.banned_weeks) == 0 and not _at_world_level(cand) and not is_generated_journeyman(cand)

func _vacate_minor_belts(b: Dictionary, reason: String) -> int:
	if b.is_empty() or b.retired: return 0
	var vacated = 0
	# Regional / Intercontinental belts, in any division he holds one.
	var held: Array = []
	for key in champions.keys():
		if typeof(champions[key]) != TYPE_DICTIONARY: continue
		for belt in REGIONAL_BELTS:
			if int(champions[key].get(belt, -1)) == int(b.id):
				held.append([int(key), belt])
	for title in held:
		var key = int(title[0]); var belt = String(title[1])
		_remove_belt(b, belt, key)
		vacated += 1
		add_news("🏳️ %s vacates the %s %s title — %s. Minor belts do not gatekeep the world level; the next eligible contender takes it." % [b.name, belt_label(belt, b), DIVISIONS[key % 100], reason])
		_elevate(key, belt, int(b.id))
	# Circuit crowns go the same way.
	var circuit_keys: Array = []
	for key in regional_champions.keys():
		if int(regional_champions[key]) == int(b.id):
			circuit_keys.append(String(key))
	for key in circuit_keys:
		var parts = key.split("|")
		var cdiv = int(parts[0]); var region = parts[1] if parts.size() > 1 else ""
		regional_champions.erase(key)
		vacated += 1
		add_news("🏳️ %s vacates the %s %s circuit crown — %s." % [b.name, region, DIVISIONS[cdiv % 100], reason])
		for cand in regional_rankings(cdiv, region):
			if int(cand.id) != int(b.id) and String(cand.get("gender", "M")) == "M" and _minor_eligible(cand):
				regional_champions[key] = int(cand.id)
				var acc = "%s %s Champion" % [region, DIVISIONS[cdiv % 100]]
				if not cand.accolades.has(acc): cand.accolades.append(acc)
				add_news("🗺️ %s %s is the new %s %s circuit champion!" % [flag_of(cand.nation), cand.name, region, DIVISIONS[cdiv % 100]])
				break
	if vacated > 0:
		b.regional_belts = b.regional_belts.filter(func(z): return not REGIONAL_BELTS.has(String(z)))
	return vacated

## Vacate if (and only if) he has reached world level. Returns count.
func _vacate_minor_if_world(b: Dictionary, reason: String = "he has reached world level") -> int:
	if b.is_empty() or b.retired: return 0
	var holds_minor = not b.get("regional_belts", []).is_empty()
	if not holds_minor:
		for key in regional_champions.keys():
			if int(regional_champions[key]) == int(b.id): holds_minor = true; break
	if not holds_minor: return 0
	if not _at_world_level(b): return 0
	return _vacate_minor_belts(b, reason)

## Weekly sweep: ranking drift can carry a minor holder into the top 10
## without a fight. Only belt holders are checked, so it stays cheap.
func _minor_belt_sweep() -> void:
	var holders: Array = []
	for key in champions.keys():
		if typeof(champions[key]) != TYPE_DICTIONARY: continue
		for belt in REGIONAL_BELTS:
			var hid = int(champions[key].get(belt, -1))
			if hid != -1 and not holders.has(hid): holders.append(hid)
	for key in regional_champions.keys():
		var hid2 = int(regional_champions[key])
		if not holders.has(hid2): holders.append(hid2)
	for hid in holders:
		_vacate_minor_if_world(by_id(int(hid)))

func _elevate(div: int, belt: String, exclude_id: int) -> void:
	if champion_of(div, belt) != -1: return
	var fallback: Dictionary = {}
	for cand in rankings(div % 100, belt if is_world_belt(belt) else "", "F" if div >= 100 else "M"):
		if cand.id != exclude_id and int(cand.banned_weeks) == 0 and not cand.retired and not is_generated_journeyman(cand):
			if REGIONAL_BELTS.has(belt) and not _minor_eligible(cand):
				continue # v3.1h: never hand a minor belt to a world-level man
			if is_world_belt(belt) and not belts_of(cand).is_empty():
				if fallback.is_empty(): fallback = cand
				continue
			_award_belt(cand, belt, div)
			add_news("%s is elevated to %s %s champion." % [cand.name, belt_label(belt, cand), DIVISIONS[div % 100]])
			if is_world_belt(belt): _set_mandatory(div, belt)
			return
	if not fallback.is_empty() and not REGIONAL_BELTS.has(belt):
		_award_belt(fallback, belt, div)
		add_news("%s is elevated to %s %s champion." % [fallback.name, belt_label(belt, fallback), DIVISIONS[div % 100]])
		if is_world_belt(belt): _set_mandatory(div, belt)

func ped_test(b: Dictionary, post_fight: bool) -> bool:
	# returns true if caught. Testing is random and uncommon.
	if not bool(b.ped_using):
		b.tests_passed = int(b.tests_passed) + 1
		return false
	var detect = 0.45 if post_fight else 0.35
	match String(settings.get("ped_testing", "Standard")):
		"Relaxed": detect *= 0.45
		"Strict": detect = clampf(detect * 1.6, 0.0, 0.9)
	if rng.randf() >= detect:
		return false
	b.ped_using = false
	b.ped_weeks = 0
	b.banned_weeks = rng.randi_range(26, 52)
	b.morale = clampi(b.morale - 25, 0, 100)
	add_news("💉 %s %s fails a drug test and is banned for %d weeks!" % [flag_of(b.nation), b.name, b.banned_weeks])
	_strip_title(b, "failed drug test")
	return true

## Recommend retirement to a stable fighter. He weighs age, form, damage,
## injuries, money earned and personality, then accepts or tells you no.
## force_accept is for tests / farewell logic.
func recommend_retirement(b: Dictionary, farewell_fight: bool = false, force_accept: bool = false) -> Dictionary:
	if b.retired: return {"ok": false, "accepted": false, "msg": "Already retired."}
	var score = 0.0
	score += maxf(0.0, float(b.age) - 30.0) * 6.0
	score += float(b.losses) * 2.5
	score += float(b.get("damage", 0.0)) * 0.55
	score += float(b.get("training_injuries", 0)) * 4.0
	score += float(b.injured_weeks) * 2.0
	if int(b.earnings) > 2000000: score += 18.0
	elif int(b.earnings) > 500000: score += 9.0
	score -= float(b.personality.confidence) * 0.35
	score -= float(b.commitment) * 0.25
	if is_champion(b): score -= 35.0
	if is_undefeated(b) and int(b.wins) >= 8: score -= 20.0
	var accept_prob = clampf(0.12 + score / 160.0, 0.03, 0.96)
	var accepted = force_accept or rng.randf() < accept_prob
	if not accepted:
		b.morale = clampi(b.morale - 6, 0, 100)
		add_news("🥊 You recommend retirement. %s shakes his head: \"I have got more in me.\" He fights on." % b.name)
		return {"ok": true, "accepted": false, "msg": "%s refuses. He believes there is more in the tank." % b.name}
	if farewell_fight and int(b.booked_bout) == -1 and not b.retired:
		b.farewell = true
		add_news("👋 %s agrees to retire after one farewell fight. Book him a send-off." % b.name)
		return {"ok": true, "accepted": true, "farewell": true, "msg": "%s accepts, after one farewell fight." % b.name}
	_retire_boxer(b, "recommended retirement")
	return {"ok": true, "accepted": true, "farewell": false, "msg": "%s hangs up the gloves." % b.name}

func _retire_boxer(b: Dictionary, reason: String) -> void:
	if b.retired: return
	b.retired = true
	b.farewell = false
	# v3.6 comeback/HOF bookkeeping: when he went, how many times, and
	# when the Hall of Fame may first vote on him (three years retired).
	b["retired_abs"] = abs_week()
	b["retirements"] = int(b.get("retirements", 0)) + 1
	b["hof_eligible_abs"] = abs_week() + 156
	b["comeback_pending"] = false
	b["comeback_rust"] = 0
	var bout = booked_bout_of(b)
	if not bout.is_empty(): cancel_booking(bout, "retirement.")
	var was_champ = is_champion(b) or not b.regional_belts.is_empty() or not b.custom_belts.is_empty()
	if reason == "life-changing injury":
		b.forced_retirement = reason
		b.accolades.append("Career ended by a life-changing injury (%d)" % year)
		add_news("🏥 Doctors force %s %s to retire after a life-changing injury. Record %d-%d (%d KO). The sport can be cruel." % [flag_of(b.nation), b.name, b.wins, b.losses, b.kos])
	else:
		var again = " for the second time" if int(b.get("retirements", 1)) >= 2 else ""
		add_news("👋 %s %s retires%s (%s) at %d with a record of %d-%d (%d KO). Amateur %d-%d.%s" % [flag_of(b.nation), b.name, again, reason, b.age, b.wins, b.losses, b.kos, int(b.get("am_wins", 0)), int(b.get("am_losses", 0)), " This one looks final." if again != "" else ""])
	if was_champ:
		_strip_title(b, reason)
	b.legacy_bonus = float(b.legacy_bonus) + 5.0
	_assign_alumni_role(b)

## Rare, accumulated: brutal KOs, damage load, repeated training injuries,
## age and bare-knuckle wear raise the risk. Never from one ordinary fight.
func _maybe_life_changing_injury(b: Dictionary, brutal: bool) -> bool:
	if b.retired: return false
	var risk = 0.0004
	risk += maxf(0.0, float(b.get("damage", 0.0)) - 55.0) * 0.00022
	risk += float(b.get("training_injuries", 0)) * 0.0009
	if brutal: risk += 0.006
	if int(b.age) >= 35: risk += 0.002
	if is_bare_knuckle(): risk *= 1.8
	if rng.randf() >= risk: return false
	_retire_boxer(b, "life-changing injury")
	return true

## Outside life: accidents, law, substances, family, fame. Toggleable.
## Includes investigations and result-overturn reviews from the screenshots.
func _outside_life_week() -> void:
	if not bool(settings.get("outside_life", true)): return
	# a couple of incidents a month across 320 men, weighted to fame/temper
	if rng.randf() > 0.55: return
	var pool: Array = []
	for i in 90:
		var b: Dictionary = boxers[rng.randi() % boxers.size()]
		if b.retired: continue
		var w = 1.0 + float(b.appeal) / 60.0 + float(b.personality.temper) / 70.0 - float(b.personality.discipline) / 90.0
		if not (b.belts as Array).is_empty(): w += 2.0
		if rng.randf() < w / 3.0: pool.append(b)
	if pool.is_empty(): return
	var b: Dictionary = pool[rng.randi() % pool.size()]
	b.life_events = int(b.get("life_events", 0)) + 1
	var roll = rng.randf()
	if roll < 0.18:
		var wks = rng.randi_range(4, 20)
		b.injured_weeks = maxi(int(b.injured_weeks), wks)
		b.fitness = clampi(b.fitness - 18, 5, 100)
		add_news("🚑 %s %s is hurt in an accident outside the ring and faces %d weeks out. His team asks for privacy." % [flag_of(b.nation), b.name, wks])
	elif roll < 0.36:
		var wks2 = rng.randi_range(3, 16)
		b.unavailable_weeks = maxi(int(b.get("unavailable_weeks", 0)), wks2)
		b.appeal = clampi(b.appeal - 8, 5, 99)
		add_news("⚖️ %s %s is held over an alleged driving offence. He is unavailable for %d weeks while lawyers argue. No verdict yet." % [flag_of(b.nation), b.name, wks2])
	elif roll < 0.50:
		b.investigated = true
		add_news("🔍 BREAKING: the sanctioning bodies open an investigation into %s over an alleged illegal substance. No violation confirmed." % b.name)
		if bool(b.ped_using) and rng.randf() < 0.65:
			ped_test(b, true)
		else:
			add_news("🔍 The %s investigation closes with no violation found. His name is cleared, mostly." % b.name)
			b.investigated = false
	elif roll < 0.62:
		# overturn review: a past loss to a PED cheat gets studied, sometimes removed
		var fixed = false
		for h in b.history:
			if String(h.result) == "L" and rng.randf() < 0.5:
				h["result"] = "NC"; h["method"] = "NC (overturned)"
				b.losses = maxi(0, int(b.losses) - 1); b.ncs = int(b.ncs) + 1
				# v3.8: the win comes off the other man's record too.
				var cheat = by_id(int(h.get("opp_id", -1)))
				if not cheat.is_empty():
					for mh in cheat.history:
						if int(mh.get("opp_id", -1)) == int(b.id) and int(mh.get("year", 0)) == int(h.get("year", 0)) and String(mh.get("result", "")) == "W":
							mh["result"] = "NC"; mh["method"] = "NC (overturned)"
							cheat.wins = maxi(0, int(cheat.wins) - 1); cheat.ncs = int(cheat.ncs) + 1
							if String(h.get("method", "")).contains("KO"): cheat.kos = maxi(0, int(cheat.kos) - 1)
							break
				add_news("📜 Review complete: %s's loss to %s is removed from his record after the opponent's substance violation. It is now a no contest." % [b.name, String(h.opp_name)])
				fixed = true
				break
		if not fixed:
			add_news("📜 Officials study removing a loss from %s's record after an old opponent's violation. No final decision." % b.name)
	elif roll < 0.76:
		b.morale = clampi(b.morale - rng.randi_range(8, 20), 0, 100)
		b.fitness = clampi(b.fitness - rng.randi_range(5, 14), 5, 100)
		add_news("🍾 Fame trouble: %s is photographed partying through camp. His trainer is furious, his fitness suffers." % b.name)
	elif roll < 0.88:
		b.morale = clampi(b.morale + rng.randi_range(6, 14), 0, 100)
		b.commitment = clampi(int(b.commitment) + 4, 5, 100)
		add_news("👶 %s becomes a father and vows to win for his family. Camp has never looked sharper." % b.name)
	else:
		b.morale = clampi(b.morale - 10, 0, 100)
		add_news("💔 Personal turmoil for %s: a public split and a custody fight drain his focus." % b.name)
	var bout = booked_bout_of(b)
	if not bout.is_empty() and (int(b.injured_weeks) > 4 or int(b.get("unavailable_weeks", 0)) > 4 or int(b.banned_weeks) > 0):
		cancel_booking(bout, "outside-life trouble forces a postponement.")

## Promoter athlete exchange: two stables swap fighters, headline news.
func _promoter_exchange() -> bool:
	if promoters.size() < 2: return false
	var p1: Dictionary = promoters[rng.randi() % promoters.size()]
	var p2: Dictionary = promoters[rng.randi() % promoters.size()]
	if int(p1.id) == int(p2.id): return false
	var s1: Array = []
	var s2: Array = []
	for b in boxers:
		if b.retired or b.mine: continue
		if int(b.promoter_id) == int(p1.id): s1.append(b)
		elif int(b.promoter_id) == int(p2.id): s2.append(b)
	if s1.is_empty() or s2.is_empty(): return false
	var x: Dictionary = s1[rng.randi() % s1.size()]
	var y: Dictionary = s2[rng.randi() % s2.size()]
	x.promoter_id = int(p2.id); y.promoter_id = int(p1.id)
	x.contract_weeks = maxi(int(x.contract_weeks), 52); y.contract_weeks = maxi(int(y.contract_weeks), 52)
	p1.stable.erase(x.id); p2.stable.erase(y.id)
	p1.stable.append(y.id); p2.stable.append(x.id)
	add_news("🔁 ATHLETE EXCHANGE: %s sends %s %s to %s, while %s %s joins %s. A first-of-its-kind trade between the rival stables." % [p1.name, flag_of(x.nation), x.name, p2.name, flag_of(y.nation), y.name, p1.name])
	return true

## BoxRec points exchange (v2.1): beating a rated, established man pays;
## beating an unrated journeyman pays almost nothing, whoever you are.
## Losing to an elite man is cheap, losing to a journeyman is ruinous.
func _update_boxrec(a: Dictionary, b: Dictionary, winner: int, method: String) -> void:
	var pa = boxrec_points(a)
	var pb = boxrec_points(b)
	if winner == -1:
		if method != "NC":
			var share = clampf((pb - pa) * 0.02, -12.0, 12.0)
			a.boxrec_points = clampf(pa + share, 0.0, 2600.0)
			b.boxrec_points = clampf(pb - share, 0.0, 2600.0)
		return
	var w = a if winner == int(a.id) else b
	var l = b if winner == int(a.id) else a
	var pw = boxrec_points(w)
	var pl = boxrec_points(l)
	var lq = clampf(record_score(l) / 900.0, 0.0, 1.3)
	var wq = clampf(record_score(w) / 900.0, 0.0, 1.3)
	var base = 1.0 if method in ["KO", "TKO", "RTD"] else 0.8
	if method == "DQ": base = 0.4
	var gain = (4.0 + 95.0 * lq) * base
	if not is_rated(l): gain = minf(gain, 7.0)
	var loss = (8.0 + 70.0 * (1.0 - clampf(wq, 0.0, 1.0))) * base
	if not is_rated(w): loss = maxf(loss, 55.0)
	w.boxrec_points = clampf(pw + gain, 0.0, 2600.0)
	l.boxrec_points = clampf(pl - loss, 0.0, 2600.0)
	# v3.6: generated journeymen stay unrated club men however often
	# they upset a prospect. Beating one still pays almost nothing.
	if is_generated_journeyman(w): w.boxrec_points = 0.0
	if is_generated_journeyman(l): l.boxrec_points = 0.0

func apply_result(f: Dictionary, quiet: bool = false) -> Dictionary:
	var a = by_id(f.a); var b = by_id(f.b)
	var purse = int(purse_for(a, b) * float(f.get("purse_mult", 1.0)))
	var fight_div = int(f.get("div", a.div)) % 100
	var champ_div = champ_key(fight_div, String(a.get("gender", "M")))
	var stakes: Array = f.get("stakes", stakes_for(a, b))
	if bool(f.get("exhibition", false)): stakes = []
	var title = not stakes.is_empty()
	var winner = int(f.winner)
	var method = String(f.method)
	# post-fight drug testing
	var caught_a = ped_test(a, true)
	var caught_b = ped_test(b, true)
	var ped_nc = false
	if (caught_a or caught_b) and method != "NC":
		ped_nc = true
		add_news("Result overturned to a no contest after the failed test.")
		winner = -1
		method = "NC"
	var gate = gate_for(a, b, int(f.get("capacity", 8000)), int(f.get("ticket_price", ticket_price)))
	var gate_to_gym = int(gate * 0.25) if a.mine or b.mine else 0
	money += gate_to_gym
	var res = {"purse": purse, "title": title, "winner": winner, "method": method, "ped_nc": ped_nc, "stakes": stakes, "gate": gate,
		"gate_to_gym": gate_to_gym, "share_a": 0, "share_b": 0, "total_to_gym": gate_to_gym}
	# Fight-night snapshots for the BoxRec record rows.
	# v3.8h: snapshot who the opponent WAS on fight night (rating, belt
	# status, title pedigree) so GOAT scoring judges quality at the time,
	# not whoever he later became or faded into.
	var snap_a = {"opp_w": int(b.wins), "opp_l": int(b.losses), "opp_d": int(b.draws),
		"opp_ovr": overall(b), "opp_champion": is_champion(b),
		"opp_former_champion": bool(b.get("former_champion", false)),
		"opp_title_wins": _title_wins_of(b), "opp_journeyman": is_generated_journeyman(b)}
	var snap_b = {"opp_w": int(a.wins), "opp_l": int(a.losses), "opp_d": int(a.draws),
		"opp_ovr": overall(a), "opp_champion": is_champion(a),
		"opp_former_champion": bool(a.get("former_champion", false)),
		"opp_title_wins": _title_wins_of(a), "opp_journeyman": is_generated_journeyman(a)}
	var totals = judge_totals(f)
	var score_text = "  ".join(totals.map(func(t): return "%d-%d" % [int(t[0]), int(t[1])]))
	var venue_name = String(f.get("venue", ""))
	if venue_name == "":
		var vv = pick_venue(4 if title else 1)
		venue_name = String(vv.name)
	var kd_note = ""
	if int(f.get("kd_a", 0)) + int(f.get("kd_b", 0)) > 0:
		kd_note = "%s down %d, %s down %d." % [a.name, int(f.kd_a), b.name, int(f.kd_b)]
	var excitement = bout_excitement(f, a, b, winner, method)
	var bout_uid = next_record_uid; next_record_uid += 1
	var hist_extra = {"uid": bout_uid, "exhibition": bool(f.get("exhibition", false)), "rounds_total": int(f.rounds_total), "venue": venue_name, "notes": kd_note,
		"belts": stakes.map(func(z): return belt_label(String(z), a)), "purse": purse,
		"scores": score_text, "referee": String(f.get("referee", "")), "stars": bout_stars_final(a, b, f), "stars_preview": bout_stars(a, b), "excitement": excitement}
	_update_boxrec(a, b, winner, method)
	if winner == -1:
		if method == "NC" or method == "Technical Draw":
			a.ncs += 1; b.ncs += 1
		else:
			a.draws += 1; b.draws += 1
			a.points += 1.0; b.points += 1.0
			# champion retains on a draw and it counts as a defence
			for belt in stakes:
				var holder = by_id(champion_of(champ_div, belt))
				if not holder.is_empty():
					var key = "%s %s" % [belt, DIVISIONS[fight_div]]
					if holder.title_history.has(key):
						holder.title_history[key]["defences"] = int(holder.title_history[key]["defences"]) + 1
		_record_history(a, b, "NC" if method == "NC" else "D", method, f.round, title, snap_a.merged(hist_extra))
		_record_history(b, a, "NC" if method == "NC" else "D", method, f.round, title, snap_b.merged(hist_extra))
		if not quiet or title:
			add_news("%s and %s: %s in the %s division%s." % [a.name, b.name, method, DIVISIONS[fight_div],
				" (%s title)" % belt_labels(stakes, a) if title else ""])
	else:
		var w = a if winner == a.id else b
		var l = b if winner == a.id else a
		if not bool(f.get("exhibition", false)):
			w.wins += 1; l.losses += 1
		w.year_wins = int(w.year_wins) + 1
		if method in ["KO", "TKO", "RTD"]:
			w.kos += 1
			w.year_kos = int(w.year_kos) + 1
		# CANVAS points (v2.1): opponent record quality decides, not rank
		# or name. Beating an unrated man barely moves you.
		var lq2 = clampf(record_score(l) / 900.0, 0.0, 1.3)
		var wq2 = clampf(record_score(w) / 900.0, 0.0, 1.3)
		var pts_gain = 1.0 + 16.0 * lq2
		if not is_rated(l): pts_gain = minf(pts_gain, 2.0)
		w.points += pts_gain
		l.points -= 2.0 + 12.0 * (1.0 - clampf(wq2, 0.0, 1.0)) if is_rated(w) else 10.0
		for body in bodies() + ["RING"]:
			var gain = (4.0 + 14.0 * lq2) if stakes.has(body) else (0.5 + 8.0 * lq2)
			w.body_points[body] = float(w.body_points.get(body, w.points)) + gain
			l.body_points[body] = float(l.body_points.get(body, l.points)) - gain * 0.7
		# v3.6 club ceiling: a generated journeyman can become a known
		# gatekeeper, never a ranked contender.
		if is_generated_journeyman(w):
			w.points = minf(float(w.points), 42.0)
			for body2 in bodies() + ["RING"]:
				w.body_points[body2] = minf(float(w.body_points.get(body2, 0.0)), 42.0)
		w.morale = clampi(w.morale + 8 + int(w.personality.confidence) / 12, 0, 100)
		l.morale = clampi(l.morale - 8 - (100 - int(l.personality.confidence)) / 12, 0, 100)
		_record_history(w, l, "W", method, f.round, title, (snap_a if w.id == a.id else snap_b).merged(hist_extra))
		_record_history(l, w, "L", method, f.round, title, (snap_b if l.id == b.id else snap_a).merged(hist_extra))
		var won_belts: Array = []
		var defended: Array = []
		if int(w.banned_weeks) == 0:
			for belt in stakes:
				if champion_of(champ_div, belt) == int(w.id):
					defended.append(belt)
					var key = "%s %s" % [belt, DIVISIONS[fight_div]]
					if w.title_history.has(key):
						w.title_history[key]["defences"] = int(w.title_history[key]["defences"]) + 1
				elif champion_of(champ_div, belt) == int(l.id):
					_remove_belt(l, belt, champ_div)
					l.former_champion = true
					_award_belt(w, belt, champ_div)
					won_belts.append(belt)
					w.year_title_wins = int(w.year_title_wins) + 1
				if is_world_belt(belt):
					_set_mandatory(champ_div, belt)
		if not won_belts.is_empty():
			add_news("🏆 %s wins the %s %s title(s) from %s by %s!" % [w.name, belt_labels(won_belts, w), DIVISIONS[fight_div], l.name, method])
			if is_undisputed(w):
				pass # undisputed news already sent by _award_belt
			elif belts_of(w).size() >= 2:
				add_news("%s now holds %d of the %d major %s belts. Unification is close." % [w.name, major_belts_of(w).size(), bodies().size(), DIVISIONS[fight_div]])
		elif not defended.is_empty():
			add_news("%s defends the %s %s title(s) against %s (%s)." % [w.name, belt_labels(defended, w), DIVISIONS[fight_div], l.name, method])
		elif not quiet:
			add_news("%s beats %s by %s in the %s division." % [w.name, l.name, method, DIVISIONS[fight_div]])
	# v3.1h: winning/defending a world title, or entering the top 10,
	# vacates Regional/Intercontinental and circuit belts at once.
	if not bool(f.get("exhibition", false)):
		_vacate_minor_if_world(a)
		_vacate_minor_if_world(b)
	if bool(f.get("superfight", false)) and winner != -1:
		var sw = by_id(winner)
		if not sw.is_empty() and int(sw.div) != fight_div:
			sw.div = fight_div
			_index_dirty = true
			add_news("👑 %s conquers a new division: %s!" % [sw.name, DIVISIONS[fight_div]])
	# opinions of each other evolve
	if int(a.brother_id) != b.id:
		var shift_a = 0
		var shift_b = 0
		if winner == a.id: shift_a = 1; shift_b = -1 if rng.randf() < 0.6 else 0
		elif winner == b.id: shift_b = 1; shift_a = -1 if rng.randf() < 0.6 else 0
		else: shift_a = 1 if rng.randf() < 0.4 else 0; shift_b = shift_a
		if method == "DQ": shift_a -= 1; shift_b -= 1
		if ped_nc: shift_a -= 1; shift_b -= 1
		set_opinion(a, b.id, opinion_of(a, b.id) + shift_a)
		set_opinion(b, a.id, opinion_of(b, a.id) + shift_b)
	for x in [a, b]:
		x.fitness = clampi(x.fitness - rng.randi_range(14, 28), 5, 100)
		x.fights_year = int(x.fights_year) + 1
		x.last_fight_abs = abs_week()
		# Realistic activity: champions 2-3 a year, contenders 3-4,
		# prospects/journeymen more, all bent by the v3.7 activity setting
		# and the man's own appetite. Injury weeks below are NOT scaled.
		var rest_base = 0
		if stakes.any(func(z): return is_world_belt(z)): rest_base = rng.randi_range(10, 16)
		elif not stakes.is_empty(): rest_base = rng.randi_range(8, 12)
		elif rank_of(x) <= 15: rest_base = rng.randi_range(7, 11)
		elif int(x.age) <= 24: rest_base = rng.randi_range(5, 8)
		else: rest_base = rng.randi_range(4, 7)
		x.rest_weeks = activity_rest_weeks(x, rest_base)
		var share = int(purse * (0.50 if winner == -1 else (0.65 if winner == x.id else 0.35)))
		if ped_nc and (caught_a and x.id == a.id or caught_b and x.id == b.id): share = int(share * 0.3)
		if x.id == a.id: res["share_a"] = share
		else: res["share_b"] = share
		x.earnings += share
		x.earnings_year = int(x.earnings_year) + share
		if x.mine:
			money += share
			res["total_to_gym"] = int(res.get("total_to_gym", 0)) + share
		var dmg_taken = (100.0 - float(f.hp_a)) if x.id == a.id else (100.0 - float(f.hp_b))
		var kd_taken = int(f.kd_a) if x.id == a.id else int(f.kd_b)
		x.damage = float(x.get("damage", 0.0)) + dmg_taken * 0.06 + float(kd_taken) * 2.2 + (3.0 if is_bare_knuckle() else 0.0)
		var inj_chance = 0.16 * (1.7 if is_bare_knuckle() else 1.0)
		if rng.randf() < inj_chance:
			x.injured_weeks = rng.randi_range(2, 10 if is_bare_knuckle() else 8)
			add_news("%s picked up an injury and needs %d weeks out." % [x.name, x.injured_weeks])
		var brutal = winner != -1 and winner != x.id and method in ["KO", "TKO", "RTD"] and (kd_taken >= 2 or dmg_taken > 85.0)
		_maybe_life_changing_injury(x, brutal)
		_circuit_progress(x, winner == x.id, stakes)
		# v3.6 comeback: first fight back done, rust burns off over the
		# next couple of bouts. A bad beating first time back can end it.
		if bool(x.get("comeback_pending", false)) and not bool(f.get("exhibition", false)):
			x["comeback_pending"] = false
			var opp_x = b if x.id == a.id else a
			if winner == x.id:
				add_news("🔙 %s wins his comeback fight against %s. The rust is real, but so is the old fire." % [x.name, opp_x.name])
			elif winner != -1:
				add_news("🔙 %s loses his comeback fight to %s. The years away showed." % [x.name, opp_x.name])
				if method in ["KO", "TKO", "RTD"] and int(x.age) >= 36 and rng.randf() < 0.45 and not x.retired:
					_retire_boxer(x, "the comeback told him the truth")
		if int(x.get("comeback_rust", 0)) > 0 and not bool(f.get("exhibition", false)):
			x["comeback_rust"] = maxi(0, int(x.comeback_rust) - 1)
		if bool(x.get("farewell", false)) and not x.retired:
			_retire_boxer(x, "farewell fight")
	_v38_after_bout(f, a, b, winner, method, excitement, title)
	res["excitement"] = excitement
	if not quiet: _invalidate_caches()
	return res

## Circuit graduation: regional -> national -> continental -> world.
func _circuit_progress(x: Dictionary, won: bool, stakes: Array) -> void:
	if x.retired: return
	if is_generated_journeyman(x):
		x.circuit = mini(circuit_of(x), 1) # club level for life
		return
	# Circuit title changes hands / is defended.
	for st in stakes:
		if String(st).ends_with(" Title") and won:
			var key = "%d|%s" % [int(x.div), String(x.get("region", ""))]
			if int(regional_champions.get(key, -1)) != int(x.id):
				regional_champions[key] = int(x.id)
				var acc = "%s %s Champion" % [String(x.get("region", "")), DIVISIONS[int(x.div)]]
				if not x.accolades.has(acc): x.accolades.append(acc)
				add_news("🗺️ %s %s is the new %s %s circuit champion!" % [flag_of(x.nation), x.name, String(x.get("region", "")), DIVISIONS[int(x.div)]])
	if won:
		x.circuit_wins = int(x.get("circuit_wins", 0)) + 1
	var lvl = circuit_of(x)
	if lvl >= 3:
		_vacate_minor_if_world(x, "he fights at world level now")
		return
	var r = rank_of(x)
	var promote = false
	if lvl == 0 and (int(x.circuit_wins) >= 3 or r <= 20): promote = true
	elif lvl == 1 and (int(x.circuit_wins) >= 6 or r <= 15): promote = true
	elif lvl == 2 and (int(x.circuit_wins) >= 9 or r <= 10 or is_champion(x)): promote = true
	if is_elite_amateur(x) and total_fights(x) <= 6: promote = true
	if promote and lvl + 1 <= proven_circuit_cap(x):
		x.circuit = lvl + 1
		add_news("🗺️ %s %s graduates to %s level%s." % [flag_of(x.nation), x.name, CIRCUITS[lvl + 1],
			" — the world opens up" if lvl + 1 == 3 else " — a wider map of opponents"])
		if x.mine:
			x.morale = clampi(int(x.morale) + 8, 0, 100)
		if lvl + 1 >= 3:
			_vacate_minor_belts(x, "he has graduated to the World circuit")

## --- Weekly world simulation ---
func _apply_diet(b: Dictionary, scale: float = 1.0) -> int:
	# CPU camps manage the weight. A stored Bulk Up or Lean Cut no longer
	# runs forever until the man has crossed half the divisions.
	if not b.mine:
		var bounds0 = frame_div_bounds(b)
		var wr0 = div_weight_range(int(b.div))
		if int(b.div) >= int(bounds0[1]) and float(b.weight_kg) > float(wr0[1]) - 1.0:
			b.diet = "Lean Cut"
		elif int(b.div) <= int(bounds0[0]) and float(b.weight_kg) < float(wr0[0]) + 1.0:
			b.diet = "Bulk Up"
		elif String(b.diet) in ["Bulk Up", "Lean Cut", "Strict Weight Cut"] and rng.randf() < 0.08:
			b.diet = "Balanced"
	var info = diet_info(String(b.diet))
	var wr = div_weight_range(int(b.div))
	var target_kg = float(wr[1]) - 0.7 if int(b.div) < DIVISIONS.size() - 1 else clampf(float(b.get("natural_kg", b.weight_kg)), 102.0, 125.0)
	var drift = float(info.weight) * 0.16 * scale + (target_kg - float(b.weight_kg)) * 0.012 * scale + rng.randf_range(-0.015, 0.015) * scale
	b.weight_kg = float(b.weight_kg) + drift
	if int(b.div) < DIVISIONS.size() - 1:
		b.weight_kg = clampf(float(b.weight_kg), float(wr[0]) - 0.6, float(wr[1]) + 1.0)
	else:
		b.weight_kg = clampf(float(b.weight_kg), 101.0, maxf(112.0, float(b.get("natural_kg", 112.0)) + 14.0))
	b.fitness = clampi(b.fitness + int(info.fitness), 0, 100)
	b.morale = clampi(b.morale + int(info.morale), 0, 100)
	if int(info.stamina) != 0 and rng.randf() < 0.25:
		b.attrs["stamina"] = clampi(int(b.attrs.stamina) + int(info.stamina), 15, 99)
	# division movement from weight
	var div = int(b.div)
	if int(b.get("booked_bout", -1)) != -1:
		return int(info.cost) if b.mine else 0 # camp weight is managed, no division hop mid-booking
	# Slow weight movement (v3.0): sustained weight beyond the limit,
	# 39-week cooldown, one division at a time, ranking penalty.
	b["weight_weeks_over"] = int(b.get("weight_weeks_over", 0)) + 1 if (div < DIVISIONS.size() - 1 and float(b.weight_kg) > float(DIV_LIMITS[div]) + 1.2) or (div > 0 and float(b.weight_kg) < float(DIV_LIMITS[div - 1]) - 1.2) else 0
	if int(b.get("weight_weeks_over", 0)) >= 26 and abs_week() - int(b.get("div_move_abs", -999)) >= 78:
		if div < DIVISIONS.size() - 1 and float(b.weight_kg) > float(DIV_LIMITS[div]) + 1.2:
			b["weight_weeks_over"] = 0
			move_division(b, div + 1, "outgrew the weight over months")
		elif div > 0 and float(b.weight_kg) < float(DIV_LIMITS[div - 1]) - 1.2:
			b["weight_weeks_over"] = 0
			move_division(b, div - 1, "made the lower weight over months")
	return int(info.cost) if b.mine else 0

func _strip_title_at(div: int, b: Dictionary) -> void:
	var key = champ_key(div % 100, String(b.get("gender", "M")))
	var held: Array = []
	for belt in all_belt_names(div % 100):
		if champion_of(key, belt) == int(b.id): held.append(belt)
	for belt in held:
		_remove_belt(b, belt, key)
		_elevate(key, belt, b.id)
	if not held.is_empty():
		add_news("%s vacates the %s %s title(s) by changing division." % [b.name, belt_labels(held, b), DIVISIONS[div % 100]])

## --- Auto-advance pause detection (hotfix 1.8h) ---
## Snapshot the stable + inbox before a week ticks, then diff after:
## auto-advance pauses the moment something needs the player's eyes.
func auto_snapshot() -> Dictionary:
	var offer_ids: Array = []
	for o in offers: offer_ids.append(int(o.get("id", -1)))
	var men: Dictionary = {}
	for b in boxers:
		if not bool(b.get("mine", false)): continue
		men[int(b.id)] = {
			"name": String(b.name), "retired": bool(b.retired),
			"injured": int(b.injured_weeks), "training_injuries": int(b.get("training_injuries", 0)),
			"unavailable": int(b.get("unavailable_weeks", 0)), "banned": int(b.banned_weeks),
			"life_events": int(b.get("life_events", 0)), "farewell": bool(b.get("farewell", false)),
			"forced": String(b.get("forced_retirement", "")),
			"investigated": bool(b.get("investigated", false))}
	return {"offers": offer_ids, "men": men, "abs": abs_week()}

## The booked bout involving one of your men that is due now, or {}.
func player_fight_due() -> Dictionary:
	for bout in booked_bouts:
		if int(bout.week_abs) > abs_week(): continue
		var ba = by_id(int(bout.a)); var bb = by_id(int(bout.b))
		if ba.is_empty() or bb.is_empty() or ba.retired or bb.retired: continue
		if bool(ba.mine) or bool(bb.mine):
			var mine = ba if bool(ba.mine) else bb
			var opp = bb if bool(ba.mine) else ba
			return {"bout": bout, "mine_id": int(mine.id), "mine_name": String(mine.name),
				"opp_name": String(opp.name), "kind": String(bout.get("kind", ""))}
	return {}

## "" = keep auto-advancing. Otherwise a human reason to pause, most
## important first: fight night, title offer, any offer, retirement,
## injury / outside-life trouble in the stable.
func auto_pause_reason(before: Dictionary) -> String:
	var due = player_fight_due()
	if not due.is_empty():
		return "🔔 Fight night: %s vs %s is due. Auto paused." % [String(due.mine_name), String(due.opp_name)]
	var seen: Array = before.get("offers", [])
	var fresh: Array = []
	for o in offers:
		if not seen.has(int(o.get("id", -1))): fresh.append(o)
	for o in fresh:
		var kind = String(o.get("kind", ""))
		var stakes: Array = o.get("stakes", [])
		if kind.contains("Title") or stakes.any(func(z): return is_world_belt(z)):
			var mine = by_id(int(o.get("mine_id", -1)))
			return "🏆 %s offer for %s in your inbox. Auto paused." % [kind if kind != "" else "Title",
				String(mine.name) if not mine.is_empty() else "your man"]
	if not fresh.is_empty():
		var o0: Dictionary = fresh[0]
		var mine0 = by_id(int(o0.get("mine_id", -1)))
		return "📨 New %s offer for %s. Auto paused." % [String(o0.get("kind", "fight")).to_lower(),
			String(mine0.name) if not mine0.is_empty() else "your man"]
	var men: Dictionary = before.get("men", {})
	for b in boxers:
		if not bool(b.get("mine", false)): continue
		var was: Dictionary = men.get(int(b.id), {})
		if was.is_empty(): continue
		if bool(b.retired) and not bool(was.retired):
			if String(b.get("forced_retirement", "")) != "":
				return "🏥 %s has been forced to retire. Auto paused." % String(b.name)
			return "👋 %s has retired. Auto paused." % String(b.name)
		if bool(b.get("farewell", false)) and not bool(was.get("farewell", false)):
			return "👋 %s agreed to a farewell fight. Auto paused." % String(b.name)
	for b in boxers:
		if not bool(b.get("mine", false)) or bool(b.retired): continue
		var was2: Dictionary = men.get(int(b.id), {})
		if was2.is_empty(): continue
		if int(b.get("training_injuries", 0)) > int(was2.get("training_injuries", 0)) \
				or int(b.injured_weeks) > int(was2.get("injured", 0)):
			return "🤕 %s is injured (%d weeks out). Auto paused." % [String(b.name), int(b.injured_weeks)]
		if int(b.get("life_events", 0)) > int(was2.get("life_events", 0)) \
				or int(b.get("unavailable_weeks", 0)) > int(was2.get("unavailable", 0)) \
				or (bool(b.get("investigated", false)) and not bool(was2.get("investigated", false))):
			return "🌃 Outside-life trouble hits %s. Auto paused." % String(b.name)
		if int(b.banned_weeks) > int(was2.get("banned", 0)):
			return "💉 %s is banned (%d weeks). Auto paused." % [String(b.name), int(b.banned_weeks)]
	return ""

## A new sanctioning body is born (IBF 1983, WBO 1988 in real careers):
## crown its first champions from the top of each division.
func _activate_new_bodies() -> void:
	if not is_real_world(): return
	for body in bodies():
		var crowned = 0
		for d in DIVISIONS.size():
			if champion_of(d, body) != -1: continue
			var ranked = rankings(d, body)
			for cand in ranked:
				if not cand.retired and int(cand.banned_weeks) == 0:
					if not champions.has(d): champions[d] = {}
					_award_belt(cand, body, d)
					crowned += 1
					break
		if crowned > 0:
			add_news("🏛️ The %s (%s) is founded and crowns its first champions across the divisions. A new belt to chase." % [belt_label(body), body_full_name(body)])

## Contracts run down. Promoter deals expire into free agency, promoters
## release men who stop winning, and your own men's deals come due.
func _contracts_week() -> void:
	for b in boxers:
		if b.retired: continue
		if int(b.get("contract_weeks", 0)) > 0:
			b.contract_weeks = int(b.contract_weeks) - 1
			if int(b.contract_weeks) == 8 and bool(b.get("mine", false)):
				add_news("📄 Contract warning: %s has eight weeks left on his deal with %s. Renew by signing him again from his page, or he walks." % [b.name, gym_name])
			if int(b.contract_weeks) <= 0:
				if bool(b.get("mine", false)):
					if int(b.morale) >= 55:
						b.contract_weeks = 104
						add_news("📄 %s renews with %s for two more years. Loyalty pays." % [b.name, gym_name])
					else:
						release_to_free_agency(b, "his contract with %s expired" % gym_name)
				elif int(b.get("promoter_id", -1)) != -1:
					var pr = promoter_of(b)
					release_to_free_agency(b, "his %s contract expired" % String(pr.get("company", pr.name)) if not pr.is_empty() else "his promoter contract expired")
	# Promoters cut dead wood: old, losing, long-injured men get released.
	if rng.randf() < 0.30 and not promoters.is_empty():
		var pool: Array = []
		for i in 90:
			var b2: Dictionary = boxers[rng.randi() % boxers.size()]
			if b2.retired or b2.mine or int(b2.get("promoter_id", -1)) == -1: continue
			if is_champion(b2): continue
			var dead = (int(b2.age) >= 34 and int(b2.losses) >= 6) or int(b2.injured_weeks) >= 10 or (int(b2.losses) >= 10 and overall(b2) < 66)
			if dead: pool.append(b2)
		if not pool.is_empty():
			var cut: Dictionary = pool[rng.randi() % pool.size()]
			var pr2 = promoter_of(cut)
			release_to_free_agency(cut, "released by %s" % String(pr2.get("company", pr2.name)) if not pr2.is_empty() else "released by his promoter")
	# Free agents get picked up by promoters if you leave them sitting.
	if rng.randf() < 0.35 and not promoters.is_empty():
		var agents: Array = []
		for i in 90:
			var b3: Dictionary = boxers[rng.randi() % boxers.size()]
			if is_free_agent(b3) and overall(b3) >= 64 and int(b3.banned_weeks) == 0 and not (just_turned_pro(b3) and abs_week() - int(b3.get("pro_since_abs", -999)) < 26):
				agents.append(b3)
		if not agents.is_empty():
			agents.sort_custom(func(x, y): return overall(x) > overall(y))
			var fa: Dictionary = agents[0]
			var pr3: Dictionary = promoters[rng.randi() % promoters.size()]
			fa.promoter_id = int(pr3.id)
			fa.contract_weeks = rng.randi_range(52, 130)
			fa.free_agent_since = -1
			(pr3.stable as Array).append(fa.id)
			add_news("🎩 %s (%s) signs free agent %s %s. The window was open; now it costs a buyout." % [pr3.name, String(pr3.get("company", pr3.nick)), flag_of(fa.nation), fa.name])

func advance_week() -> void:
	_invalidate_caches()
	week += 1
	if week > 52:
		_year_end_awards()
		week = 1; year += 1
		_age_everyone()
		_activate_new_bodies()
	_contracts_week()
	_minor_belt_sweep() # v3.1h: top-10 drift vacates minor belts
	var diet_costs = 0
	for b in boxers:
		if b.retired: continue
		# BoxRec inactivity decay: points bleed away when a man sits out.
		if abs_week() - int(b.get("last_fight_abs", -99)) > 26:
			b.boxrec_points = clampf(boxrec_points(b) * 0.995, 0.0, 2600.0)
		if b.injured_weeks > 0: b.injured_weeks -= 1
		if b.rest_weeks > 0: b.rest_weeks -= 1
		if int(b.get("unavailable_weeks", 0)) > 0: b.unavailable_weeks = int(b.unavailable_weeks) - 1
		if b.banned_weeks > 0:
			b.banned_weeks -= 1
			if b.banned_weeks == 0:
				add_news("%s returns from his drug ban." % b.name)
		b.fitness = clampi(b.fitness + (6 if b.training == "Rest & Recover" else 3), 0, 100)
		if b.mine or int(b.booked_bout) != -1 or (int(b.id) + week) % 2 == 0:
			diet_costs += _apply_diet(b, 1.0 if (b.mine or int(b.booked_bout) != -1) else 2.0)
		if b.mine and b.injured_weeks == 0 and b.banned_weeks == 0:
			_train(b)
			if int(b.booked_bout) != -1: _train(b) # fight camp: double sessions
		if not b.mine and rng.randf() < 0.003:
			b.training_injuries = int(b.get("training_injuries", 0)) + 1
			b.injured_weeks = maxi(int(b.injured_weeks), rng.randi_range(2, 6))
			b.damage = float(b.get("damage", 0.0)) + 2.0
		# AI PED temptation: rare, driven by personality and desperation
		if not b.mine and not bool(b.ped_using) and int(b.banned_weeks) == 0:
			var temptation = 0.0003
			temptation += float(100 - int(b.personality.discipline)) / 100.0 * 0.0008
			temptation += float(b.personality.temper) / 100.0 * 0.0004
			if b.morale < 35: temptation += 0.0006
			if rng.randf() < temptation:
				b.ped_using = true
				b.ped_weeks = 0
		if bool(b.ped_using):
			b.ped_weeks = int(b.ped_weeks) + 1
			if rng.randf() < 0.25:
				b.attrs["power"] = clampi(int(b.attrs.power) + 1, 15, 99)
			if rng.randf() < 0.2:
				b.attrs["stamina"] = clampi(int(b.attrs.stamina) + 1, 15, 99)
	# random out-of-competition testing: a small sample each week
	for i in 4:
		var tb: Dictionary = boxers[rng.randi() % boxers.size()]
		if not tb.retired and int(tb.banned_weeks) == 0: ped_test(tb, false)
	_smart_weight_moves()
	# Booked bouts whose date has arrived headline this week's card.
	var due: Array = []
	for bout in booked_bouts.duplicate():
		if int(bout.week_abs) <= abs_week():
			var ba = by_id(int(bout.a)); var bb = by_id(int(bout.b))
			if ba.is_empty() or bb.is_empty() or ba.retired or bb.retired:
				cancel_booking(bout, "a fighter has retired.")
			elif ba.mine or bb.mine:
				if int(bout.week_abs) == abs_week():
					add_news("🔔 FIGHT WEEK: your man is due in the ring. Open his page and fight!")
			else:
				due.append(bout)
	_run_weekly_card(due)
	# Keep the calendar full weeks ahead.
	var guard = 0
	while booked_bouts.size() < activity_booked_target() and guard < activity_booked_target() * 2:
		guard += 1
		if not _schedule_cpu_bout(activity_booking_lead()): break
	_v3_week()
	_outside_life_week()
	if rng.randf() < 0.06: _promoter_exchange()
	_promoter_week()
	_cpu_offers_week()
	_callouts_and_mandatories()
	_v38_week()
	var wages = 0
	for b in boxers:
		if b.mine and not b.retired: wages += 400 + overall(b) * 12
	money -= wages + diet_costs
	if wages > 0 and week % 4 == 0:
		add_news("Stable wages, camp and diet costs this month: £%d." % ((wages + diet_costs) * 4))

func _sim_bout(x: Dictionary, y: Dictionary, rounds: int, quiet: bool = true, opts: Dictionary = {}) -> Dictionary:
	opts["fast"] = true # CPU bout: skip commentary + punch-stat generation nobody sees
	var f = new_fight(x, y, rounds, opts.get("stakes", []), opts)
	while not f.done:
		fight_round(f, ai_fightplan(f, x, y, 0), ai_fightplan(f, y, x, 1))
	var res = apply_result(f, quiet)
	res["fight"] = f
	return res

func _card_bout_entry(x: Dictionary, y: Dictionary, billing: String, res: Dictionary) -> Dictionary:
	var f: Dictionary = res.fight
	var winner_name = "Draw"
	if int(res.winner) == int(x.id): winner_name = x.name
	elif int(res.winner) == int(y.id): winner_name = y.name
	elif String(res.method) == "NC": winner_name = "No contest"
	return {"billing": billing, "a_name": x.name, "b_name": y.name,
		"a_flag": flag_of(x.nation), "b_flag": flag_of(y.nation),
		"div": DIVISIONS[int(f.get("div", x.div))], "rounds": int(f.rounds_total),
		"stakes": res.get("stakes", []), "winner": winner_name,
		"method": String(res.method), "round": int(f.round), "stars_bout": bout_stars(x, y)}

func _pick_opponent(x: Dictionary, pool: Array) -> Dictionary:
	# Test a shuffled handful of nearby candidates, not all 28 with two
	# full eligibility checks each: that was half the weekly sim cost.
	var xi = pool.find(x)
	var idxs: Array = []
	for yi in range(maxi(0, xi - 14), mini(pool.size(), xi + 15)):
		if pool[yi].id != x.id: idxs.append(yi)
	idxs.shuffle()
	if circuit_of(x) <= 1:
		var xregion = String(x.get("region", ""))
		idxs.sort_custom(func(p, q): return (0 if String(pool[p].get("region", "")) == xregion else 1) < (0 if String(pool[q].get("region", "")) == xregion else 1))
	if early_career(x) or bool(x.get("comeback_pending", false)): # learning/comeback fights first: journeymen to the front
		idxs.sort_custom(func(p, q): return (0 if is_journeyman(pool[p]) else 1) < (0 if is_journeyman(pool[q]) else 1))
	var tested = 0
	for yi in idxs:
		if tested >= 10: break
		tested += 1
		var y: Dictionary = pool[yi]
		if bool(challenge_check(x, y).ok) or bool(challenge_check(y, x).ok):
			return y
	return {}

func _run_weekly_card(due: Array = []) -> void:
	var venue = pick_venue()
	if not due.is_empty():
		# The card sits where its biggest booked bout was signed.
		var top_bout: Dictionary = due[0]
		card_venue_override = {"name": String(top_bout.venue), "nation": "", "stars": int(top_bout.stars), "flag": String(top_bout.venue_flag)}
		venue = card_venue_override
	var is_ppv = false
	for bout in due:
		if String(bout.kind) == "SUPERFIGHT": is_ppv = true
	var card_name = CARD_NAMES[rng.randi() % CARD_NAMES.size()]
	if is_ppv:
		ppv_counter += 1
		card_name = "CANVAS PPV %d" % ppv_counter
		add_news("📺 %s is official: a numbered pay-per-view superfight headlines at %s. Where legends are made." % [card_name, String(venue.name)])
	elif is_bare_knuckle():
		card_name = "Bare Knuckle " + card_name
	var card = {"week": week, "year": year, "venue": String(venue.name),
		"venue_flag": String(venue.get("flag", flag_of(String(venue.get("nation", "British"))))), "stars": int(venue.stars),
		"name": card_name, "bouts": [], "ppv": is_ppv, "bare_knuckle": is_bare_knuckle()}
	var fought: Dictionary = {}
	for bout in due:
		var x = by_id(int(bout.a)); var y = by_id(int(bout.b))
		if x.is_empty() or y.is_empty(): continue
		x.booked_bout = -1; y.booked_bout = -1; x.booked_opp = -1; y.booked_opp = -1
		x.rest_weeks = 0; y.rest_weeks = 0
		booked_bouts.erase(bout)
		var opts = {"stakes": bout.stakes, "div": int(bout.div), "purse_mult": float(bout.purse_mult),
			"bias_id": int(bout.bias_id), "superfight": bool(bout.superfight), "kind": String(bout.kind),
			"venue": String(bout.venue), "venue_flag": String(bout.venue_flag)}
		var res = _sim_bout(x, y, int(bout.rounds), false, opts)
		var billing = String(bout.kind).to_upper() if String(bout.kind) in ["SUPERFIGHT", "World Title"] else ("MAIN EVENT" if card.bouts.is_empty() else "Booked Bout")
		card.bouts.append(_card_bout_entry(x, y, billing, res))
		fought[x.id] = true; fought[y.id] = true
	# tournament bouts headline when a tournament is running
	_maybe_start_tournament()
	for t in tournaments:
		if bool(t.get("done", false)): continue
		var entrants: Array = t.entrants
		var next_round: Array = []
		var stage = "Quarter-final" if entrants.size() == 8 else ("Semi-final" if entrants.size() == 4 else "FINAL")
		for i in range(0, entrants.size() - 1, 2):
			var x = by_id(int(entrants[i]))
			var y = by_id(int(entrants[i + 1]))
			if x.is_empty() or y.is_empty() or x.retired or y.retired:
				next_round.append(int(entrants[i]))
				continue
			x.rest_weeks = 0; y.rest_weeks = 0; x.injured_weeks = 0; y.injured_weeks = 0
			var res = _sim_bout(x, y, 10, false)
			card.bouts.append(_card_bout_entry(x, y, "%s %s" % [String(t.name), stage], res))
			fought[x.id] = true; fought[y.id] = true
			var adv = int(res.winner)
			if adv == -1: adv = int(x.id) if overall(x) >= overall(y) else int(y.id)
			next_round.append(adv)
		t.entrants = next_round
		if next_round.size() == 1:
			t.done = true
			var champ = by_id(int(next_round[0]))
			if not champ.is_empty():
				champ.tournament_wins = int(champ.tournament_wins) + 1
				champ.accolades.append("Winner of the %s (%s, %d)" % [String(t.name), DIVISIONS[int(t.div)], year])
				champ.points += 40.0
				champ.earnings += 150000
				champ.earnings_year = int(champ.earnings_year) + 150000
				if champ.mine: money += 150000
				mandatories["%d:%s" % [int(t.div), bodies()[rng.randi() % bodies().size()]]] = champ.id
				add_news("🏆 %s %s wins the %s at %s and becomes mandatory challenger!" % [flag_of(champ.nation), champ.name, String(t.name), DIVISIONS[int(t.div)]])
	# main event: a title fight most weeks, mandatory or unification when possible
	var divs: Array = []
	for d in DIVISIONS.size(): divs.append(d)
	divs.shuffle()
	var billing_queue = ["MAIN EVENT", "CO-MAIN EVENT"]
	for d in divs:
		if card.bouts.size() >= activity_card_bouts(): break
		var pool: Array = []
		for b in rankings(d):
			if not b.mine and available(b) and not fought.has(b.id) and int(b.fights_year) < activity_year_cap() and activity_wants_fight(b): pool.append(b)
		if pool.size() < 2: continue
		var x: Dictionary = {}
		var y: Dictionary = {}
		var billing = billing_queue.pop_front() if not billing_queue.is_empty() else "Undercard"
		if billing != "Undercard":
			# find a champion and his mandatory / a rival champion for unification
			var bodies_shuffled = bodies()
			bodies_shuffled.shuffle()
			for body in bodies_shuffled:
				var holder = by_id(champion_of(d, body))
				if holder.is_empty() or holder.mine or not available(holder) or fought.has(holder.id): continue
				var mand = by_id(mandatory_for(d, body))
				if not mand.is_empty() and not mand.mine and available(mand) and not fought.has(mand.id) and not brothers_refuse(holder, mand):
					x = holder; y = mand
					break
				# unification against another belt holder
				for body2 in bodies():
					if body2 == body: continue
					var other = by_id(champion_of(d, body2))
					if not other.is_empty() and other.id != holder.id and not other.mine and available(other) and not fought.has(other.id):
						x = holder; y = other
						break
				if not x.is_empty(): break
				y = _pick_opponent(holder, pool)
				if not y.is_empty():
					x = holder
					break
		if x.is_empty():
			x = pool[rng.randi() % mini(16, pool.size())]
			y = _pick_opponent(x, pool)
		if x.is_empty() or y.is_empty() or x.id == y.id: continue
		if not bool(challenge_check(x, y).ok) and not bool(challenge_check(y, x).ok): continue
		var stakes = stakes_for(x, y)
		var rounds = rounds_for(x, y, stakes)
		var res2 = _sim_bout(x, y, rounds, billing == "Undercard")
		card.bouts.append(_card_bout_entry(x, y, billing, res2))
		fought[x.id] = true; fought[y.id] = true
	# off-card bouts in every division keep rankings and records moving
	var off_divs: Array = range(DIVISIONS.size()); off_divs.shuffle()
	for d in off_divs:
		var pool2: Array = []
		for b in rankings(d):
			if not b.mine and available(b) and not fought.has(b.id) and int(b.fights_year) < activity_year_cap() and activity_wants_fight(b): pool2.append(b)
		var off_n = int(activity_offcard_bouts()) + (1 if rng.randf() < activity_offcard_bouts() - floor(activity_offcard_bouts()) else 0)
		for i in off_n:
			if pool2.size() < 2: break
			var x2: Dictionary = pool2[rng.randi() % pool2.size()]
			var y2 = _pick_opponent(x2, pool2)
			if y2.is_empty(): continue
			_sim_bout(x2, y2, rounds_for(x2, y2), true)
			fought[x2.id] = true; fought[y2.id] = true
	cards.push_front(card)
	if cards.size() > 16: cards.resize(16)
	tournaments = tournaments.filter(func(t): return not bool(t.get("done", false)))
	var main_text = ""
	if not card.bouts.is_empty():
		var m: Dictionary = card.bouts[0]
		main_text = " Main event: %s vs %s, %s by %s." % [m.a_name, m.b_name, m.winner, m.method]
	add_news("🎟️ %s at %s (%s): %d bouts.%s" % [String(card.name), String(card.venue), "★".repeat(int(card.stars)), card.bouts.size(), main_text])

func _maybe_start_tournament() -> void:
	if not tournaments.is_empty(): return
	if week % 26 != 0: return
	if rng.randf() > clampf(activity_mult(), 0.0, 1.0): return # rare-activity worlds run fewer tournaments
	var d = rng.randi() % DIVISIONS.size()
	var entrants: Array = []
	for b in rankings(d):
		if entrants.size() >= 8: break
		if int(b.banned_weeks) == 0 and not b.retired and not is_undisputed(b) and int(b.booked_bout) == -1 and not b.mine and not is_generated_journeyman(b):
			entrants.append(b.id)
	if entrants.size() < 8: return
	tournament_counter += 1
	var tname = "Paragon Tournament" if tournament_counter % 2 == 1 else "Grand Tournament"
	tournaments.append({"name": tname, "div": d, "entrants": entrants, "done": false, "started_week": week})
	add_news("🏆 The %s is announced at %s. Eight contenders, winner becomes mandatory challenger." % [tname, DIVISIONS[d]])

func _callouts_and_mandatories() -> void:
	# rivalries and callouts keep the world talking between cards
	for i in 2:
		var d = rng.randi() % DIVISIONS.size()
		var r = rankings(d)
		if r.size() < 6: continue
		var x: Dictionary = r[rng.randi() % mini(12, r.size())]
		var y: Dictionary = r[rng.randi() % mini(8, r.size())]
		if x.id == y.id or x.retired or y.retired: continue
		var lines = [
			"%s calls out %s: \"Stop hiding behind the rankings.\"",
			"%s demands a rematch with %s after their last meeting.",
			"Face-off! %s and %s had to be separated at a press conference.",
			"%s says %s is \"food\" and wants him next.",
			"Promoters are circling %s vs %s after heated words online.",
		]
		add_news("🎤 " + (lines[rng.randi() % lines.size()] % [x.name, y.name]))
		set_opinion(x, y.id, opinion_of(x, y.id) - 1)
	# mandatory challengers are ordered regularly; purse bids when a champion stalls
	if week % 6 == 0:
		var d2 = rng.randi() % DIVISIONS.size()
		var body = bodies()[rng.randi() % bodies().size()]
		_set_mandatory(d2, body)
		var holder = by_id(champion_of(d2, body))
		var mand = by_id(mandatory_for(d2, body))
		if not holder.is_empty() and not mand.is_empty():
			if holder.mine:
				add_news("📜 The %s orders you to defend against mandatory challenger %s %s. Purse bid won by rival promoters: the fight pays double." % [belt_label(body), flag_of(mand.nation), mand.name])
			else:
				add_news("📜 %s orders %s to defend against mandatory challenger %s. Purse bids are open." % [belt_label(body), holder.name, mand.name])

func _promoter_week() -> void:
	offers = offers.filter(func(o): return int(o.expires_abs) >= abs_week())
	if promoters.is_empty(): _generate_promoters()
	var pr: Dictionary = promoters[rng.randi() % promoters.size()]
	# 1) Superfight offer to the player's stable.
	if week % 3 == 0 and offers.size() < 3:
		for mine in my_stable():
			if int(mine.booked_bout) != -1 or int(mine.banned_weeks) > 0: continue
			var worthy = is_champion(mine) or not mine.undisputed_divs.is_empty() or rank_of(mine) <= 5 or (is_undefeated(mine) and int(mine.wins) >= 10)
			if not worthy: continue
			var targets: Array = []
			for d in [int(mine.div) - 1, int(mine.div), int(mine.div) + 1]:
				if d < 0 or d >= DIVISIONS.size(): continue
				for body in bodies():
					var holder = by_id(champion_of(d, body))
					if not holder.is_empty() and holder.id != mine.id and not holder.mine and int(holder.booked_bout) == -1:
						targets.append(holder)
			if targets.is_empty(): continue
			var opp: Dictionary = targets[rng.randi() % targets.size()]
			var purse = int(purse_for(mine, opp) * rng.randf_range(3.0, 6.0)) + int(pr.wealth) / 500
			var sf_weeks = rng.randi_range(5, 8)
			var sf_venue = pick_venue(4)
			if not bool(challenge_check(mine, opp, int(opp.div) != int(mine.div), sf_weeks).ok) and not bool(challenge_check(opp, mine, int(opp.div) != int(mine.div), sf_weeks).ok):
				continue
			offers.append({"id": next_bout_id, "promoter_id": int(pr.id), "mine_id": int(mine.id),
				"opp_id": int(opp.id), "purse": purse, "weeks": sf_weeks,
				"expires_abs": abs_week() + 4, "superfight": int(opp.div) != int(mine.div),
				"kind": "Superfight", "rounds": 5 if is_bare_knuckle() else 12, "venue": String(sf_venue.name),
				"venue_flag": flag_of(String(sf_venue.nation)), "stars": int(sf_venue.stars),
				"stakes": stakes_for(mine, opp) if int(mine.div) == int(opp.div) else [],
				"from_name": "%s \"%s\"" % [pr.name, pr.nick], "negotiations": 0, "short_notice": false,
				"note": "Step-aside and site money included." if int(pr.corruption) > 50 else "Clean money, big stage."})
			next_bout_id += 1
			pr.offers_made = int(pr.offers_made) + 1
			add_news("🎩 %s \"%s\" offers %s a superfight vs %s %s (%s) for %s. Accept or decline in Promoters." % [pr.name, pr.nick, mine.name, flag_of(opp.nation), opp.name, DIVISIONS[opp.div], "£" + str(purse)])
			break
	# 2) CPU superfight: former undisputed / champion crosses weight for a belt.
	if rng.randf() < clampf(0.10 * activity_mult(), 0.02, 0.30):
		var movers: Array = []
		for d in DIVISIONS.size():
			for body in bodies():
				var holder_m = by_id(champion_of(d, body))
				if not holder_m.is_empty() and not holder_m.mine and not holder_m.retired and int(holder_m.booked_bout) == -1 and available(holder_m) and not movers.has(holder_m):
					movers.append(holder_m)
		if not movers.is_empty():
			var mover: Dictionary = movers[rng.randi() % movers.size()]
			var target_div = int(mover.div) + (1 if rng.randf() < 0.5 else -1)
			if target_div >= 0 and target_div < DIVISIONS.size():
				var holder2 = by_id(champion_of(target_div, bodies()[rng.randi() % bodies().size()]))
				if not holder2.is_empty() and not holder2.mine and int(holder2.booked_bout) == -1 and available(holder2):
					book_bout(mover, holder2, rng.randi_range(6, 10), "SUPERFIGHT", rng.randf_range(4.0, 8.0), int(pr.id), true)
					add_news("🎩 %s bankrolls the superfight. Rich men make the fights rankings cannot." % pr.name)
	# 3) Corruption: mandatory bypass / step-aside, poaching, PED cover rumours.
	if rng.randi_range(1, 100) <= int(pr.corruption) and rng.randf() < 0.35:
		var d2 = rng.randi() % DIVISIONS.size()
		var body2 = bodies()[rng.randi() % bodies().size()]
		var mand = by_id(mandatory_for(d2, body2))
		var holder3 = by_id(champion_of(d2, body2))
		if not mand.is_empty() and not holder3.is_empty() and mand.id != holder3.id:
			if mand.mine:
				var step = rng.randi_range(50000, 250000)
				money += step
				add_news("💸 %s pays your mandatory challenger %s step-aside money (£%d) so his champion can take a richer fight. Corrupt? Legal? Both." % [pr.name, mand.name, step])
			else:
				add_news("💸 Rumours: %s paid step-aside money and the %s mandatory %s was quietly bypassed." % [pr.name, belt_label(body2), mand.name])
			_set_mandatory(d2, body2)
	if rng.randf() < 0.20:
		var free_agents: Array = []
		for i in 120:
			var b: Dictionary = boxers[rng.randi() % boxers.size()]
			if not b.mine and not b.retired and int(b.promoter_id) == -1 and overall(b) >= 62 and (b.belts as Array).is_empty():
				free_agents.append(b)
		if not free_agents.is_empty():
			var fa: Dictionary = free_agents[rng.randi() % free_agents.size()]
			fa.promoter_id = int(pr.id)
			fa.contract_weeks = rng.randi_range(52, 130)
			fa.free_agent_since = -1
			pr.stable.append(fa.id)
			add_news("🎩 %s signs free agent %s %s. Signing him away now costs real money." % [pr.name, flag_of(fa.nation), fa.name])
	for b in boxers:
		if bool(b.ped_using) and int(b.promoter_id) == int(pr.id) and int(pr.corruption) > 55 and rng.randf() < 0.3:
			# (scan is cheap: ped_using is rare and short-circuits)
			add_news("🤫 Whispers that %s's people made a drug test disappear for %s. Nothing proven. Nothing ever is." % [pr.name, b.name])
			break


## --- CPU fight offers inbox (v1.5) ---
## The other side comes to you: CPU boxers' camps, matchmakers and promoters
## offer bouts to your stable. Accept, decline, or negotiate the purse up
## and risk them walking away. Offers expire.
func offers_badge() -> int:
	return offers.size()

func generate_cpu_offer(force: bool = false) -> Dictionary:
	offers = offers.filter(func(o): return int(o.get("expires_abs", 0)) >= abs_week())
	if offers.size() >= 6: return {}
	var stable: Array = []
	for mine in my_stable():
		if int(mine.booked_bout) == -1 and int(mine.banned_weeks) == 0 and int(mine.injured_weeks) == 0:
			stable.append(mine)
	if stable.is_empty(): return {}
	if not force and rng.randf() > clampf(0.8 * activity_mult(), 0.12, 1.0): return {}
	# Local men first. Regional and National fighters are the ones who can
	# stall for lack of dates, so their camps ring before World names.
	var stable_order = {}
	for man in stable: stable_order[int(man.id)] = rng.randf()
	stable.sort_custom(func(x, y):
		if circuit_of(x) != circuit_of(y): return circuit_of(x) < circuit_of(y)
		return float(stable_order[int(x.id)]) < float(stable_order[int(y.id)]))
	for mine in stable:
		var pool: Array = []
		for opp in rankings(int(mine.div), "", String(mine.get("gender", "M"))):
			if opp.mine or opp.id == mine.id: continue
			if int(opp.booked_bout) != -1 or int(opp.banned_weeks) > 0 or int(opp.injured_weeks) > 0: continue
			if not force and not activity_wants_fight(opp): continue # his camp is in no rush at this activity level
			var local_score = local_offer_score(mine, opp)
			var rank_window = 100 if local_score >= 70.0 else (28 if local_score >= 35.0 else 18)
			if absi(rank_of(opp) - rank_of(mine)) > rank_window: continue
			var dup = false
			for o in offers:
				if int(o.mine_id) == int(mine.id) and int(o.opp_id) == int(opp.id): dup = true
			if dup: continue
			if bool(challenge_check(mine, opp, false, 4).ok) or bool(challenge_check(opp, mine, false, 4).ok):
				pool.append(opp)
		if pool.is_empty(): continue
		# Local fighters first. A Regional or National man takes a home
		# opponent when one is eligible, then a neighbouring scene, and
		# only then the wider world.
		if circuit_of(mine) <= 1:
			var home_pool = pool.filter(func(c): return local_offer_score(mine, c) >= 70.0)
			var near_pool = pool.filter(func(c): return local_offer_score(mine, c) >= 35.0)
			if not home_pool.is_empty(): pool = home_pool
			elif not near_pool.is_empty(): pool = near_pool
		# Prefer grudge rematches, title men, undefeated tests, then near ranks.
		var scores = {}
		for cand in pool:
			var sc = rng.randf_range(0.0, 18.0) + local_offer_score(mine, cand)
			if early_career(mine) and is_journeyman(cand): sc += 35.0 # learning fight money
			if opinion_of(mine, cand.id) <= -1: sc += 30.0
			if is_champion(cand): sc += 25.0
			if is_undefeated(cand) and int(cand.wins) >= 8: sc += 15.0
			sc -= absi(rank_of(cand) - rank_of(mine)) * 1.5
			scores[int(cand.id)] = sc
		pool.sort_custom(func(x, y): return float(scores[int(x.id)]) > float(scores[int(y.id)]))
		var opp: Dictionary = pool[rng.randi() % mini(4, pool.size())]
		var stakes = stakes_for(mine, opp)
		var check = challenge_check(mine, opp, false, 4)
		if not bool(check.ok): check = challenge_check(opp, mine, false, 4)
		var short_notice = rng.randf() < 0.18 and stakes.is_empty()
		var kind = "Keep-Busy"
		var mult = rng.randf_range(0.85, 1.15)
		if is_elite_amateur(mine) and total_fights(mine) >= 10 and is_champion(opp):
			kind = "World Title Shot"
			mult = rng.randf_range(1.5, 2.2)
		if stakes.any(func(z): return is_world_belt(z)) and kind != "World Title Shot":
			kind = "World Title Shot" if is_champion(opp) else "Title Defence"
			mult = rng.randf_range(1.3, 1.9)
		elif stakes.any(func(z): return String(z).ends_with(" Title")):
			kind = "Regional Title"
			mult = rng.randf_range(0.9, 1.3)
		elif not stakes.is_empty():
			kind = "Regional Title"
			mult = rng.randf_range(1.1, 1.5)
		elif short_notice:
			kind = "Short-Notice"
			mult = rng.randf_range(1.8, 2.5) # late replacement money
		elif opinion_of(mine, opp.id) <= -1:
			kind = "Grudge Rematch"
			mult = rng.randf_range(1.25, 1.6)
		elif rank_of(opp) <= 5 and rank_of(mine) <= 15:
			kind = "Eliminator"
			mult = rng.randf_range(1.1, 1.45)
		elif rank_of(opp) < rank_of(mine) - 5:
			kind = "Step-Up Test"
			mult = rng.randf_range(1.2, 1.55)
		elif is_undefeated(opp) and int(opp.wins) >= 8:
			kind = "Undefeated Test"
			mult = rng.randf_range(1.1, 1.4)
		var is_local_show = local_offer_score(mine, opp) >= 70.0 and circuit_of(mine) <= 1
		if is_local_show and kind == "Keep-Busy": kind = "Local Show"
		var weeks = rng.randi_range(1, 2) if short_notice else rng.randi_range(4, 8)
		var venue = pick_venue(4 if kind in ["World Title Shot", "Title Defence", "Eliminator"] else 1)
		var promoter_id = int(opp.get("promoter_id", -1))
		var from_name = "Team %s" % surname_of(String(opp.name))
		if promoter_id >= 0 and promoter_id < promoters.size() and rng.randf() < 0.7:
			var pr: Dictionary = promoters[promoter_id]
			from_name = "%s \"%s\"" % [pr.name, pr.nick]
		elif not promoters.is_empty() and rng.randf() < 0.4:
			var pr2: Dictionary = promoters[rng.randi() % promoters.size()]
			promoter_id = int(pr2.id)
			from_name = "%s \"%s\"" % [pr2.name, pr2.nick]
		var purse = int(purse_for(mine, opp) * mult)
		var notes = {
			"World Title Shot": "They are giving your man his shot. On their show, on their terms.",
			"Title Defence": "A voluntary defence offer. Good money, real risk.",
			"Regional Title": "A belt, a ranking boost, and a payday.",
			"Short-Notice": "Their opponent pulled out. Late replacement, bonus purse, short camp.",
			"Grudge Rematch": "Bad blood sells. They want the rematch and they are paying for it.",
			"Eliminator": "Win this and a title shot follows. They know it too.",
			"Step-Up Test": "They think your man is a name they can build their fighter on. Prove them wrong.",
			"Undefeated Test": "Somebody's 0 has got to go, and they are paying to find out whose.",
			"Keep-Busy": "A date, a purse, and rounds in the bank.",
			"Local Show": "A home crowd, a local rival and rounds in the bank. Win in front of your own people and the next door opens."}
		if not bool(challenge_check(mine, opp, false, weeks).ok) and not bool(challenge_check(opp, mine, false, weeks).ok):
			continue
		var offer = {"id": next_bout_id, "promoter_id": promoter_id, "mine_id": int(mine.id),
			"opp_id": int(opp.id), "purse": purse, "weeks": weeks,
			"expires_abs": abs_week() + (1 if short_notice else rng.randi_range(2, 4)),
			"superfight": false, "kind": kind, "rounds": int(check.get("rounds", rounds_for(mine, opp, stakes))),
			"venue": String(venue.name), "venue_flag": flag_of(String(venue.nation)),
			"stars": int(venue.stars), "stakes": stakes, "from_name": from_name,
			"negotiations": 0, "short_notice": short_notice,
			"note": String(notes.get(kind, "An offer is on the table."))}
		next_bout_id += 1
		offers.append(offer)
		add_news("📨 OFFER (%s): %s offers %s a fight vs %s %s (#%d, %s) — %s purse, %d rounds at %s on %s. Check your Offers inbox." % [
			kind, from_name, mine.name, flag_of(opp.nation), opp.name, rank_of(opp), tier_of(opp),
			"£" + str(purse), int(offer.rounds), String(venue.name), fmt_date_abs(abs_week() + weeks)])
		return offer
	return {}

func _cpu_offers_week() -> void:
	if rng.randf() < 0.06:
		if not generate_comeback_offer().is_empty(): return
	if my_stable().is_empty(): return
	generate_cpu_offer()
	if rng.randf() < clampf(0.3 * activity_mult(), 0.04, 0.75):
		generate_cpu_offer()

## v3.6 comeback offers: a promoter wants your retired fighter back
## against a journeyman, or a retired legend wants your active man as
## the name on his comeback poster. Accepting unretires him first.
func generate_comeback_offer(force: bool = false) -> Dictionary:
	offers = offers.filter(func(o): return int(o.get("expires_abs", 0)) >= abs_week())
	if offers.size() >= 6: return {}
	for o in offers:
		if String(o.get("kind", "")) == "Comeback Fight": return {}
	# Flavour A: your own retired fighter, journeyman opponent lined up.
	var own_retired: Array = []
	for b in boxers:
		if b.mine and b.retired and bool(comeback_eligibility(b).ok):
			own_retired.append(b)
	if not own_retired.is_empty() and (force or rng.randf() < 0.6):
		var man: Dictionary = own_retired[rng.randi() % own_retired.size()]
		var opp = find_comeback_opponent(man)
		if not opp.is_empty():
			var purse_a = 120000 + int(man.appeal) * 4500
			var venue_a = pick_venue(3)
			var offer_a = {"id": next_bout_id, "promoter_id": -1, "mine_id": int(man.id),
				"opp_id": int(opp.id), "purse": purse_a, "weeks": rng.randi_range(6, 9),
				"expires_abs": abs_week() + 3, "superfight": false, "kind": "Comeback Fight",
				"rounds": 8, "venue": String(venue_a.name), "venue_flag": flag_of(String(venue_a.nation)),
				"stars": int(venue_a.stars), "stakes": [], "from_name": "A promoter with a chequebook",
				"negotiations": 0, "short_notice": false, "comeback_id": int(man.id),
				"note": "%s has been in the gym again. Accept and he comes out of retirement — slower, rusty, ranking to re-earn — starting against journeyman %s." % [man.name, opp.name]}
			next_bout_id += 1
			offers.append(offer_a)
			add_news("📨 COMEBACK OFFER: %s is wanted back. £%d to return against %s at %s. Accept in your Offers inbox and he unretires." % [man.name, purse_a, opp.name, String(venue_a.name)])
			return offer_a
	# Flavour B: a retired legend wants your active fighter.
	var stable = my_stable().filter(func(x): return int(x.booked_bout) == -1 and int(x.banned_weeks) == 0 and int(x.injured_weeks) == 0)
	if stable.is_empty(): return {}
	var legends: Array = []
	for b in boxers:
		if b.mine or not b.retired: continue
		if int(b.appeal) < 62: continue
		if not bool(comeback_eligibility(b).ok): continue
		legends.append(b)
	if legends.is_empty(): return {}
	legends.shuffle()
	for leg in legends.slice(0, 12):
		for mine in stable:
			if int(leg.div) != int(mine.div): continue
			if String(leg.get("gender", "M")) != String(mine.get("gender", "M")): continue
			var purse_b = 200000 + int(leg.appeal) * 6000
			var venue_b = pick_venue(4)
			var offer_b = {"id": next_bout_id, "promoter_id": -1, "mine_id": int(mine.id),
				"opp_id": int(leg.id), "purse": purse_b, "weeks": rng.randi_range(7, 10),
				"expires_abs": abs_week() + 3, "superfight": false, "kind": "Comeback Fight",
				"rounds": 10, "venue": String(venue_b.name), "venue_flag": flag_of(String(venue_b.nation)),
				"stars": int(venue_b.stars), "stakes": [], "from_name": "Team %s" % surname_of(String(leg.name)),
				"negotiations": 0, "short_notice": false, "comeback_id": int(leg.id),
				"note": "Retired %s wants %s as the name on his comeback poster. He will be rusty and slower — and he was a legend for a reason." % [leg.name, mine.name]}
			next_bout_id += 1
			offers.append(offer_b)
			add_news("📨 COMEBACK OFFER: retired %s wants to return against your %s. £%d at %s. Accept in your Offers inbox." % [leg.name, mine.name, purse_b, String(venue_b.name)])
			return offer_b
	return {}

## Haggle: purse up 15-30% if they bite, but they may walk away.
## Each round of haggling raises the walk-away risk and burns expiry time.
func negotiate_offer(offer_id: int) -> Dictionary:
	for o in offers.duplicate():
		if int(o.id) != offer_id: continue
		var mine = by_id(int(o.mine_id)); var opp = by_id(int(o.opp_id))
		var talks = int(o.get("negotiations", 0))
		if talks >= 3:
			return {"ok": false, "walked": false, "purse": int(o.purse),
				"msg": "They will not move another penny. Take it or leave it."}
		var leverage = 0.45 + float(mine.appeal) / 250.0
		if is_champion(mine): leverage += 0.15
		if is_undefeated(mine) and int(mine.wins) >= 10: leverage += 0.1
		if String(o.get("kind", "")) == "Short-Notice": leverage += 0.15 # they need you
		var walk_risk = clampf(0.38 - leverage * 0.35 + float(talks) * 0.14, 0.06, 0.55)
		o["negotiations"] = talks + 1
		o["expires_abs"] = maxi(abs_week(), int(o.expires_abs) - 1)
		if rng.randf() < walk_risk:
			offers.erase(o)
			add_news("📨 %s walks away from the table. The %s offer for %s vs %s is dead. You pushed too hard." % [
				String(o.get("from_name", "The other camp")), String(o.get("kind", "fight")), mine.name, opp.name])
			set_opinion(opp, mine.id, opinion_of(opp, mine.id) - 1)
			return {"ok": false, "walked": true, "purse": 0,
				"msg": "They walked away. The offer is gone."}
		var bump = rng.randf_range(0.15, 0.30)
		o["purse"] = int(float(o.purse) * (1.0 + bump))
		add_news("🤝 Negotiation works: %s raises the purse for %s vs %s to £%d." % [
			String(o.get("from_name", "The other camp")), mine.name, opp.name, int(o.purse)])
		return {"ok": true, "walked": false, "purse": int(o.purse),
			"msg": "Purse raised to £%d. Push again and they might walk." % int(o.purse)}
	last_offer_msg = "That offer no longer exists."
	return {"ok": false, "walked": false, "purse": 0, "msg": last_offer_msg}

func accept_offer(offer_id: int) -> bool:
	for o in offers.duplicate():
		if int(o.id) != offer_id: continue
		var mine = by_id(int(o.mine_id)); var opp = by_id(int(o.opp_id))
		if mine.is_empty() or opp.is_empty():
			last_offer_msg = "The fight collapsed: one of the fighters is no longer available."
			add_news("📨 " + last_offer_msg)
			offers.erase(o)
			return false
		# v3.6 comeback offer: unretire him first, then book. A legend
		# returning against your man skips the journeyman-first rule —
		# your man IS the comeback fight he signed for.
		var comeback_id = int(o.get("comeback_id", -1))
		if comeback_id != -1:
			var returning = by_id(comeback_id)
			if returning.is_empty() or not returning.retired:
				last_offer_msg = "The comeback collapsed: he is no longer retired and waiting."
				add_news("📨 " + last_offer_msg)
				offers.erase(o)
				return false
			var elig = comeback_eligibility(returning)
			if not bool(elig.ok):
				last_offer_msg = "The comeback collapsed: %s" % String(elig.reason)
				add_news("📨 " + last_offer_msg)
				offers.erase(o)
				return false
			_activate_comeback(returning, int(o.purse) / 2, "comeback offer accepted")
			if returning.id == opp.id:
				returning["comeback_pending"] = false # your man is the test
			else:
				returning.contract_weeks = maxi(int(returning.contract_weeks), 78)
				returning.promoter_id = -1
				returning.free_agent_since = -1
			returning.rest_weeks = 0
		var is_super = bool(o.get("superfight", false)) or String(o.get("kind", "")) == "Superfight"
		var base_purse = maxi(1, purse_for(mine, opp))
		var mult = clampf(float(o.purse) / float(base_purse), 0.5, 9.0) if not is_super else 4.0
		var kind = "SUPERFIGHT" if is_super else String(o.get("kind", "Bout"))
		# Matchmaking is directional. A higher-ranked camp can call out
		# your man even when he cannot challenge upward himself, so an
		# accepted offer books whichever way round the bodies allow.
		var bout = book_bout(mine, opp, int(o.weeks), kind, mult, int(o.promoter_id), is_super)
		if bout.is_empty():
			bout = book_bout(opp, mine, int(o.weeks), kind, mult, int(o.promoter_id), is_super)
		if bout.is_empty():
			var why = String(challenge_check(mine, opp, is_super, int(o.weeks)).reason)
			var why2 = String(challenge_check(opp, mine, is_super, int(o.weeks)).reason)
			if why == "" or (why2 != "" and why2.length() < why.length()): why = why2
			if why == "": why = "The sanctioning bodies refused it."
			last_offer_msg = "The fight collapsed: %s" % why
			add_news("📨 " + last_offer_msg)
			return false
		# honour the offered venue where the deal was made
		if String(o.get("venue", "")) != "":
			bout["venue"] = String(o.venue)
			bout["venue_flag"] = String(o.get("venue_flag", bout.venue_flag))
			bout["stars"] = int(o.get("stars", bout.stars))
		money += int(o.purse) / 4 # signing money up front
		last_offer_msg = "Offer accepted. %s vs %s is booked for %s at %s. Signing money banked: £%d." % [
			mine.name, opp.name, fmt_date_abs(int(bout.week_abs)), String(bout.venue), int(o.purse) / 4]
		add_news("📨 Offer accepted (%s). %s vs %s is on at %s. Signing money banked: £%d." % [
			kind, mine.name, opp.name, String(bout.venue), int(o.purse) / 4])
		offers.erase(o)
		return true
	last_offer_msg = "That offer no longer exists."
	return false

func decline_offer(offer_id: int) -> void:
	last_offer_msg = "Offer declined."
	for o in offers.duplicate():
		if int(o.id) == offer_id:
			var mine2 = by_id(int(o.mine_id)); var opp2 = by_id(int(o.opp_id))
			add_news("📨 You turn down the %s offer from %s for %s. They will remember." % [
				String(o.get("kind", "fight")), String(o.get("from_name", "the other camp")),
				mine2.name if not mine2.is_empty() else "your fighter"])
			if not opp2.is_empty() and not mine2.is_empty():
				set_opinion(opp2, mine2.id, opinion_of(opp2, mine2.id) - 1)
			offers.erase(o)

func _year_end_awards() -> void:
	var best: Dictionary = {}
	var best_score = -1.0
	var young: Dictionary = {}
	var young_score = -1.0
	for b in boxers:
		if b.retired: continue
		var score = float(b.year_wins) * 3.0 + float(b.year_kos) * 2.0 + float(b.year_title_wins) * 8.0
		if score > best_score:
			best_score = score; best = b
		if int(b.age) <= 23 and score > young_score:
			young_score = score; young = b
	if not best.is_empty() and best_score > 0.0:
		best.awards = int(best.awards) + 1
		best.accolades.append("Boxer of the Year (%d)" % year)
		best.legacy_bonus = float(best.legacy_bonus) + 25.0
		add_news("🌟 %s %s is Boxer of the Year %d!" % [flag_of(best.nation), best.name, year])
	if not young.is_empty() and young_score > 0.0 and young.id != best.id:
		young.awards = int(young.awards) + 1
		young.accolades.append("Young Boxer of the Year (%d)" % year)
		young.legacy_bonus = float(young.legacy_bonus) + 15.0
		add_news("🌟 %s %s is Young Boxer of the Year %d!" % [flag_of(young.nation), young.name, year])
	# v3.8 expanded awards from tracked candidates.
	for kind in ["fight", "ko", "upset"]:
		var cand: Dictionary = year_candidates.get(kind, {})
		if cand.is_empty(): continue
		var label = {"fight": "Fight of the Year", "ko": "Knockout of the Year", "upset": "Upset of the Year"}[kind]
		var cx = by_id(int(cand.get("x_id", -1)))
		if kind == "fight":
			add_news("🌟 %s %d: %s vs %s. A war people will argue about for years." % [label, year, String(cand.x_name), String(cand.y_name)])
			for zid in [int(cand.x_id), int(cand.y_id)]:
				var z = by_id(zid)
				if not z.is_empty():
					z.awards = int(z.awards) + 1
					z.accolades.append("%s (%d)" % [label, year])
					add_footnote(z, "Shared the %s with %s." % [label, String(cand.y_name) if zid == int(cand.x_id) else String(cand.x_name)])
		elif not cx.is_empty():
			cx.awards = int(cx.awards) + 1
			cx.accolades.append("%s (%d)" % [label, year])
			cx.legacy_bonus = float(cx.legacy_bonus) + 12.0
			add_news("🌟 %s %d: %s %s, for the %s of %s." % [label, year, flag_of(String(cx.nation)), String(cx.name), String(cand.method), String(cand.y_name)])
	year_candidates = {}
	for b in boxers:
		b.earnings_prev = int(b.earnings_year)
		b.earnings_year = 0
		b.year_wins = 0; b.year_kos = 0; b.year_title_wins = 0; b.fights_year = 0

func _train(b: Dictionary) -> void:
	var focus: String = b.training
	var young = b.age < b.peak_age
	var room = float(b.potential - overall(b))
	if focus == "Rest & Recover":
		b.fitness = clampi(b.fitness + 8, 0, 100)
		b.morale = clampi(b.morale + 1, 0, 100)
		return
	var keys: Array = []
	match focus:
		"Power": keys = ["power", "toughness", "strength", "cross", "hook"]
		"Speed": keys = ["speed", "footwork", "hand_speed", "agility", "reflexes"]
		"Defence": keys = ["defence", "chin", "guarding", "reflexes"]
		"Stamina": keys = ["stamina", "toughness", "agility"]
		"Ring IQ": keys = ["ring_iq", "jab", "cunning", "dexterity"]
		_: keys = ATTRS.duplicate() + EXT_ATTRS.duplicate()
	var chance = 0.22 if young else 0.08
	chance *= 0.6 + float(b.personality.discipline) / 125.0
	chance *= 0.7 + float(b.commitment) / 200.0
	if room <= 0.0: chance *= 0.3
	for k in keys:
		if rng.randf() < chance and int(b.attrs[k]) < 99:
			b.attrs[k] = int(b.attrs[k]) + 1
			b.attr_delta[k] = int(b.attr_delta.get(k, 0)) + 1
	b.fitness = clampi(b.fitness - 2, 0, 100)
	# Gym wars leave marks. Repeated training injuries feed the rare
	# life-changing injury risk.
	if rng.randf() < 0.006 + float(b.get("damage", 0.0)) * 0.00004:
		b.training_injuries = int(b.get("training_injuries", 0)) + 1
		b.injured_weeks = maxi(int(b.injured_weeks), rng.randi_range(2, 7))
		b.damage = float(b.get("damage", 0.0)) + 2.5
		add_news("🏋️ %s is hurt in training (injury #%d) and needs %d weeks out." % [b.name, int(b.training_injuries), int(b.injured_weeks)])
		_maybe_life_changing_injury(b, false)

func _age_everyone() -> void:
	var newcomers: Array = []
	for b in boxers:
		if b.retired:
			b.age += 1 # retired men still get older (comeback/HOF clocks)
			continue
		b.age += 1
		if b.age > b.peak_age:
			var decline = float(b.age - b.peak_age)
			for k in ["speed", "stamina", "footwork", "chin", "reflexes", "agility", "hand_speed"]:
				if rng.randf() < 0.35 + decline * 0.06:
					var drop = rng.randi_range(1, 3)
					b.attrs[k] = maxi(15, int(b.attrs[k]) - drop)
					b.attr_delta[k] = int(b.attr_delta.get(k, 0)) - drop
		elif b.age < b.peak_age - 2:
			for k in ATTRS:
				if rng.randf() < 0.22 and overall(b) < b.potential:
					b.attrs[k] = mini(99, int(b.attrs[k]) + 1)
		var retire_chance = 0.0
		if b.age >= 38: retire_chance = 0.45
		elif b.age >= 35: retire_chance = 0.18
		elif b.age >= 33 and b.losses >= 8: retire_chance = 0.08
		if rng.randf() < retire_chance:
			_retire_boxer(b, "age")
			if is_real_mode():
				continue # ALL real: the next real debuts replace retirees
			if is_real_journeymen_mode():
				# The club pool refills itself: a fresh generated
				# journeyman takes the retired man's undercard place,
				# same division and sex. Real debuts are the prospects.
				var jb = make_journeyman(int(b.div), String(b.get("gender", "M")))
				newcomers.append(jb)
				continue
			var nb = make_boxer(b.div, rng.randf_range(0.05, 0.35), rng.randi_range(18, 22))
			if String(b.get("gender", "M")) == "F":
				nb["gender"] = "F"
				nb["name"] = FEMALE_FIRST[rng.randi() % FEMALE_FIRST.size()] + " " + surname_of(String(nb.name))
			# occasionally the newcomer is a younger brother of an active fighter
			if rng.randf() < 0.10:
				var candidates: Array = []
				for c in boxers:
					if not c.retired and int(c.brother_id) == -1 and absi(int(c.div) - int(nb.div)) <= 1:
						candidates.append(c)
				if not candidates.is_empty():
					var elder: Dictionary = candidates[rng.randi() % candidates.size()]
					_make_brother(elder, nb)
					add_news("👬 %s, younger brother of %s, turns professional at %s." % [nb.name, elder.name, DIVISIONS[nb.div]])
			newcomers.append(nb)
			add_news("Amateur prospect %s %s (%s) turns professional at %s." % [flag_of(nb.nation), nb.name, nb.nation, DIVISIONS[nb.div]])
	# A fresh class of amateurs turns pro every year (generated/mixed),
	# 0-0 with amateur pedigree, signable before promoters grab them.
	if is_real_journeymen_mode():
		# Yearly top-up of the club pool only where a division thinned out.
		for d in DIVISIONS.size():
			var active_m = 0; var active_f = 0
			for x in boxers:
				if int(x.div) == d and not x.retired:
					if String(x.get("gender", "M")) == "F": active_f += 1
					else: active_m += 1
			if active_m < int(DIV_POOL[d]): newcomers.append(make_journeyman(d, "M"))
			if women_mode() != "Off" and active_f < int(WOMEN_POOL[d]): newcomers.append(make_journeyman(d, "F"))
	elif not is_real_mode():
		for d in DIVISIONS.size():
			var prospect = make_boxer(d, rng.randf_range(0.08, 0.62), rng.randi_range(18, 23))
			newcomers.append(prospect)
	for nb in newcomers:
		nb.free_agent_since = abs_week()
		nb.pro_since_abs = abs_week()
		nb.debut_year = year
		nb.circuit = 0
		for body in bodies() + ["RING"]:
			nb.body_points[body] = float(nb.points) + rng.randf_range(-10.0, 10.0)
			if is_generated_journeyman(nb):
				nb.body_points[body] = minf(float(nb.body_points[body]), 30.0)
		boxers.append(nb)
	# Real greats (and journeymen) debut in their real year.
	if String(settings.get("roster", "Generated")) != "Generated":
		var present: Dictionary = {}
		for b in boxers:
			if bool(b.get("real", false)): present[String(b.get("real_name", b.name))] = true
		for r in real_rows():
			if int(r.debut) == year and not present.has(String(r.name)):
				var nb2 = make_real_boxer(r, year)
				nb2.wins = 0; nb2.losses = 0; nb2.draws = 0; nb2.kos = 0; nb2.history = []
				nb2.free_agent_since = abs_week()
				nb2.pro_since_abs = abs_week()
				nb2.promoter_id = -1; nb2.contract_weeks = 0
				for body in bodies() + ["RING"]:
					nb2.body_points[body] = float(nb2.points) + rng.randf_range(-10.0, 10.0)
				nb2.circuit = 0
				boxers.append(nb2)
				add_news("🌍 %s %s turns professional at %s, 0-0 off a %s amateur career. He is a free agent — sign him before a promoter does." % [flag_of(nb2.nation), nb2.name, DIVISIONS[int(nb2.div)], amateur_label(nb2)])
		_index_dirty = true
	ensure_local_scene()

func just_turned_pro(b: Dictionary) -> bool:
	return total_fights(b) == 0 and int(b.get("pro_since_abs", -1)) >= 0 and abs_week() - int(b.get("pro_since_abs", -999)) <= 104

func recruits() -> Array:
	# Just-turned-pro amateurs headline (sign them before a promoter
	# does), then free agents of ANY ranking, then promoter buyouts.
	var prospects: Array = []
	var agents: Array = []
	var others: Array = []
	for b in boxers:
		if b.retired or b.mine or int(b.banned_weeks) != 0: continue
		if is_free_agent(b) and just_turned_pro(b):
			prospects.append(b)
		elif is_free_agent(b):
			agents.append(b)
		elif others.size() < 400:
			others.append(b) # rich divisions: promoter men are almost all ranked 18+
	prospects.sort_custom(func(x, y): return int(y.get("pedigree", 0)) + overall(y) > int(x.get("pedigree", 0)) + overall(x))
	agents.sort_custom(func(x, y): return overall(x) > overall(y))
	others.shuffle()
	if String(settings.get("start_level", "Regional")) == "Regional":
		others.sort_custom(func(x, y): return circuit_of(x) < circuit_of(y))
	var out: Array = prospects.slice(0, 10) + agents.slice(0, 12) + others.slice(0, 12)
	return out.slice(0, 28)

func free_agents() -> Array:
	var out: Array = []
	for b in boxers:
		if is_free_agent(b): out.append(b)
	out.sort_custom(func(x, y): return overall(x) > overall(y))
	return out

## Signing/creating under a Regional start puts your man on his home
## circuit whatever his old standing, unless he is a champion/elite.
func apply_start_level(b: Dictionary) -> void:
	b["region"] = region_of(String(b.nation))
	if String(settings.get("start_level", "Regional")) == "Regional" and not is_champion(b) and not is_elite_amateur(b):
		b.circuit = 0
		b.circuit_wins = 0
	elif String(settings.get("start_level", "Regional")) == "National" and not is_champion(b):
		b.circuit = mini(circuit_of(b), 1)

func my_stable() -> Array:
	var out: Array = []
	for b in boxers:
		if b.mine and not b.retired: out.append(b)
	out.sort_custom(func(x, y): return overall(x) > overall(y))
	return out


## --- v2.0 Sandbox: the player runs the whole sport -------------------
## CPU bookings, offers, promoters and auto-advance keep running; these
## are god-controls layered on top. Every action posts news.
func sandbox_book(a: Dictionary, b: Dictionary, rounds: int, stakes: Array = [], venue_name: String = "", weeks_ahead: int = 4) -> Dictionary:
	if a.is_empty() or b.is_empty() or a.id == b.id or a.retired or b.retired: return {}
	for x in [a, b]:
		var old = booked_bout_of(x)
		if not old.is_empty(): cancel_booking(old, "🧪 Sandbox rebooks %s." % x.name)
	var venue = pick_venue(3)
	if venue_name != "":
		for v in all_venues():
			if String(v.name) == venue_name: venue = v
	var clean_stakes: Array = []
	for belt in stakes:
		if bodies().has(String(belt)) or REGIONAL_BELTS.has(String(belt)) or String(belt) == "RING":
			clean_stakes.append(String(belt))
	var bout = {"id": next_bout_id, "a": int(a.id), "b": int(b.id),
		"week_abs": abs_week() + maxi(1, weeks_ahead), "rounds": clampi(rounds, 4, 12),
		"stakes": clean_stakes, "kind": "🧪 SANDBOX" + (" TITLE" if not clean_stakes.is_empty() else ""),
		"purse_mult": 2.0, "promoter_id": -1, "superfight": int(a.div) != int(b.div),
		"venue": String(venue.name), "venue_flag": flag_of(String(venue.nation)),
		"capacity": int(venue.capacity), "stars": int(venue.stars),
		"div": int(a.div), "bias_id": -1}
	next_bout_id += 1
	booked_bouts.append(bout)
	for x in [a, b]:
		x.booked_bout = int(bout.id)
		x.booked_opp = int(b.id) if x.id == a.id else int(a.id)
		x.booked_abs = int(bout.week_abs)
	add_news("🧪 SANDBOX BOOKED: %s %s vs %s %s, %d rounds at %s in %d weeks%s." % [flag_of(a.nation), a.name, flag_of(b.nation), b.name, int(bout.rounds), String(bout.venue), weeks_ahead, " for the " + belt_labels(clean_stakes, a) + " title(s)" if not clean_stakes.is_empty() else ""])
	return bout

## Strip/demote: belt gone, morale craters, promoter fumes, and a proud
## or ageing man may walk away from the sport entirely. elevate=true
## crowns the next contender (vacate); false leaves it vacant (demote).
func sandbox_strip(b: Dictionary, belt: String = "", elevate: bool = false) -> Dictionary:
	var held = held_titles(b)
	if belt != "": held = held.filter(func(t): return String(t[1]) == belt)
	if held.is_empty(): return {"ok": false, "msg": "%s holds no such belt." % b.name}
	var labels: Array = []
	for title in held:
		labels.append("%s %s" % [DIVISIONS[int(title[0]) % 100], belt_label(String(title[1]), b)])
		_remove_belt(b, String(title[1]), int(title[0]))
		if elevate: _elevate(int(title[0]), String(title[1]), b.id)
	sync_belt_list(b)
	b.morale = clampi(int(b.morale) - 28, 0, 100)
	b.former_champion = true
	var prom = promoter_of(b)
	add_news("🧪 SANDBOX DEMOTION: %s %s is stripped of the %s title(s). Morale craters%s." % [flag_of(b.nation), b.name, ", ".join(labels), " and %s is furious" % String(prom.get("company", prom.name)) if not prom.is_empty() else ""])
	var retire_prob = 0.06 + maxf(0.0, float(b.age) - 30.0) * 0.035 + maxf(0.0, 45.0 - float(b.morale)) * 0.006
	retire_prob -= float(b.personality.confidence) * 0.0015
	var retired_now = rng.randf() < clampf(retire_prob, 0.02, 0.65)
	if retired_now:
		_retire_boxer(b, "walked away after being demoted")
	return {"ok": true, "retired": retired_now, "msg": "%s stripped of %s.%s" % [b.name, ", ".join(labels), " He retires in disgust." if retired_now else ""]}

func sandbox_award(b: Dictionary, belt: String) -> Dictionary:
	if b.retired: return {"ok": false, "msg": "Retired men hold no belts."}
	var div = int(b.div)
	var prev = by_id(champion_of(div, belt))
	if not prev.is_empty() and prev.id != b.id:
		_remove_belt(prev, belt, div)
		prev.morale = clampi(int(prev.morale) - 14, 0, 100)
		sync_belt_list(prev)
	_award_belt(b, belt, div)
	sync_belt_list(b)
	b.morale = clampi(int(b.morale) + 15, 0, 100)
	add_news("🧪 SANDBOX: %s %s is handed the %s %s title%s." % [flag_of(b.nation), b.name, belt_label(belt, b), DIVISIONS[div], " taken from " + prev.name if not prev.is_empty() and prev.id != b.id else ""])
	return {"ok": true, "msg": "%s is %s %s champion." % [b.name, belt_label(belt, b), DIVISIONS[div]]}

func sandbox_injure(b: Dictionary, weeks: int) -> void:
	b.injured_weeks = maxi(int(b.injured_weeks), weeks)
	b.fitness = clampi(int(b.fitness) - (10 if weeks <= 6 else 25), 5, 100)
	b.damage = float(b.get("damage", 0.0)) + float(weeks) * 0.6
	var bout = booked_bout_of(b)
	if not bout.is_empty() and weeks > 4: cancel_booking(bout, "🧪 Sandbox injury postpones it.")
	add_news("🧪 SANDBOX: %s %s is hurt and faces %d weeks out." % [flag_of(b.nation), b.name, weeks])

func sandbox_heal(b: Dictionary) -> void:
	b.injured_weeks = 0; b.unavailable_weeks = 0; b.banned_weeks = 0
	b.fitness = 100; b.damage = maxf(0.0, float(b.get("damage", 0.0)) - 20.0)
	add_news("🧪 SANDBOX: %s %s is fully healed and cleared to fight." % [flag_of(b.nation), b.name])

func sandbox_retire(b: Dictionary) -> void:
	_retire_boxer(b, "🧪 Sandbox decree")

func sandbox_unretire(b: Dictionary) -> void:
	b.retired = false; b.forced_retirement = ""; b.farewell = false
	b.morale = clampi(int(b.morale) + 10, 0, 100)
	_index_dirty = true
	add_news("🧪 SANDBOX: %s %s comes out of retirement. The gloves are back on." % [flag_of(b.nation), b.name])

func sandbox_move_division(b: Dictionary, target: int) -> bool:
	var bout = booked_bout_of(b)
	if not bout.is_empty(): cancel_booking(bout, "🧪 Sandbox moves %s." % b.name)
	return move_division(b, target, "🧪 Sandbox decree")

## Sandbox record edits keep the record page matching the totals with
## greyed invented rows (no real opponent is falsely credited).
func _sandbox_record_rows(b: Dictionary, result: String, delta: int) -> void:
	if delta > 0:
		for i in delta:
			b.history.append({"opp_id": -1, "opp_name": random_name(String(NATIONS[rng.randi() % NATIONS.size()])),
				"opp_nation": String(b.nation), "opp_w": rng.randi_range(0, 12), "opp_l": rng.randi_range(0, 12), "opp_d": 0,
				"result": result, "method": "KO" if result == "W" else "Unanimous Decision", "round": rng.randi_range(1, 8),
				"rounds_total": 8, "week": week, "year": year, "title": false, "div": DIVISIONS[int(b.div)],
				"venue": "", "belts": [], "purse": 0, "scores": "", "referee": "", "uid": 0, "notes": "Sandbox edit."})
	elif delta < 0:
		var remove_n = -delta
		for i in range(b.history.size() - 1, -1, -1):
			if remove_n <= 0: break
			var h: Dictionary = b.history[i]
			if int(h.get("opp_id", -1)) == -1 and String(h.get("result", "")) == result:
				b.history.remove_at(i); remove_n -= 1

func sandbox_edit(b: Dictionary, what: String, delta: int) -> void:
	match what:
		"attrs":
			for k in b.attrs.keys():
				b.attrs[k] = clampi(int(b.attrs[k]) + delta, 15, 99)
			_ovr_cache.clear()
			add_news("🧪 SANDBOX: %s's attributes %s by %d across the board." % [b.name, "rise" if delta > 0 else "fall", absi(delta)])
		"morale":
			b.morale = clampi(int(b.morale) + delta, 0, 100)
		"age":
			b.age = clampi(int(b.age) + delta, 15, 70)
			add_news("🧪 SANDBOX: %s is now %d years old. Do not ask how." % [b.name, b.age])
		"money":
			money += delta
			b.earnings = maxi(0, int(b.earnings) + delta)
		"win":
			b.wins = maxi(0, int(b.wins) + delta)
			if delta > 0: b.kos = mini(int(b.wins), int(b.kos) + delta)
			_sandbox_record_rows(b, "W", delta)
		"loss":
			b.losses = maxi(0, int(b.losses) + delta)
			_sandbox_record_rows(b, "L", delta)
	if what in ["win", "loss"]:
		b.points = seed_canvas_points(b)
		b["boxrec_points"] = seed_boxrec(b)
		_rank_cache.clear(); _rank_of_cache.clear()

## dest: -2 = your stable, -1 = free agent, >=0 = promoter id.
func sandbox_transfer(b: Dictionary, dest: int) -> void:
	var old = promoter_of(b)
	if not old.is_empty(): (old.stable as Array).erase(b.id)
	if dest == -2:
		b.mine = true; b.promoter_id = -1; b.contract_weeks = 104; b.free_agent_since = -1
		add_news("🧪 SANDBOX: %s %s is transferred to %s." % [flag_of(b.nation), b.name, gym_name])
	elif dest == -1:
		release_to_free_agency(b, "🧪 Sandbox release")
	else:
		for pr in promoters:
			if int(pr.id) == dest:
				b.mine = false; b.promoter_id = dest; b.contract_weeks = 104; b.free_agent_since = -1
				(pr.stable as Array).append(b.id)
				add_news("🧪 SANDBOX: %s %s is transferred to %s (%s)." % [flag_of(b.nation), b.name, pr.name, String(pr.get("company", pr.nick))])
				return

func sandbox_life_event(b: Dictionary, kind: String) -> void:
	b.life_events = int(b.get("life_events", 0)) + 1
	match kind:
		"accident":
			b.injured_weeks = maxi(int(b.injured_weeks), 10); b.fitness = clampi(int(b.fitness) - 18, 5, 100)
			add_news("🚑 🧪 %s %s is hurt in an accident outside the ring. Ten weeks out." % [flag_of(b.nation), b.name])
		"legal":
			b.unavailable_weeks = maxi(int(b.get("unavailable_weeks", 0)), 8); b.appeal = clampi(int(b.appeal) - 8, 5, 99)
			add_news("⚖️ 🧪 %s %s is held over an alleged offence. Unavailable eight weeks." % [flag_of(b.nation), b.name])
		"fame":
			b.morale = clampi(int(b.morale) - 15, 0, 100); b.fitness = clampi(int(b.fitness) - 10, 5, 100)
			add_news("🍾 🧪 Fame trouble: %s parties through camp." % b.name)
		_:
			b.morale = clampi(int(b.morale) + 12, 0, 100)
			add_news("👶 🧪 %s becomes a father and vows to win for his family." % b.name)

func sandbox_drug_fail(b: Dictionary) -> void:
	b.ped_using = false; b.ped_weeks = 0
	b.banned_weeks = rng.randi_range(26, 52)
	b.morale = clampi(int(b.morale) - 25, 0, 100)
	add_news("💉 🧪 SANDBOX: %s %s fails a drug test and is banned for %d weeks!" % [flag_of(b.nation), b.name, b.banned_weeks])
	_strip_title(b, "failed drug test")

func save_game(path: String = "user://canvas_slot1.json") -> bool:
	var data = {"week": week, "year": year, "money": money, "gym_name": gym_name,
		"save_name": save_name, "next_id": next_id, "champions": champions,
		"news": news, "boxers": boxers, "cards": cards, "tournaments": tournaments,
		"mandatories": mandatories, "tournament_counter": tournament_counter,
		"oldest_champion": oldest_champion, "regional_champions": regional_champions,
		"booked_bouts": booked_bouts, "custom_belts": custom_belts,
		"custom_venues": custom_venues, "promoters": promoters, "offers": offers,
		"next_bout_id": next_bout_id, "next_record_uid": next_record_uid, "credibility": credibility, "credibility_ledger": credibility_ledger,
		"fighter_requests": fighter_requests, "promises": promises, "callouts": callouts,
		"world_era": world_era, "year_candidates": year_candidates, "next_request_id": next_request_id, "settings": settings, "ppv_counter": ppv_counter, "version": "4.3", "gym_level": gym_level, "staff": staff, "broadcast": broadcast, "ticket_price": ticket_price, "hof_inducted": hof_inducted, "fighter_library": fighter_library, "saved_fightplans": saved_fightplans}
	# Binary variant encoding is far faster than JSON.stringify on a
	# 642-boxer world and roughly half the size; load detects the magic.
	var raw_bytes = var_to_bytes(data)
	var bytes = raw_bytes.compress(FileAccess.COMPRESSION_ZSTD)
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f == null: return false
	f.store_buffer("CNV8".to_ascii_buffer())
	f.store_32(raw_bytes.size())
	f.store_buffer(bytes)
	f.close()
	# Tiny sidecar so title/slot screens never parse the whole save.
	var stable_n = 0
	for b in boxers:
		if bool(b.get("mine", false)) and not bool(b.get("retired", false)): stable_n += 1
	var meta = {"save_name": save_name, "week": week, "year": year, "money": money,
		"stable": stable_n, "champions": champions.size()}
	var mf = FileAccess.open(path + ".meta", FileAccess.WRITE)
	if mf != null:
		mf.store_string(JSON.stringify(meta))
		mf.close()
	return true

static func _read_save_data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null: return {}
	var raw = f.get_buffer(f.get_length())
	f.close()
	if raw.size() > 8 and raw.slice(0, 4).get_string_from_ascii() == "CNV8":
		var orig_size = raw.decode_u32(4)
		var v: Variant = bytes_to_var(raw.slice(8).decompress(orig_size, FileAccess.COMPRESSION_ZSTD))
		return v if typeof(v) == TYPE_DICTIONARY else {}
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

static func slot_summary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	if FileAccess.file_exists(path + ".meta"):
		var mf = FileAccess.open(path + ".meta", FileAccess.READ)
		if mf != null:
			var meta: Variant = JSON.parse_string(mf.get_as_text())
			mf.close()
			if typeof(meta) == TYPE_DICTIONARY and meta.has("save_name"):
				return {"save_name": String(meta.save_name), "week": int(meta.get("week", 1)),
					"year": int(meta.get("year", 2027)), "money": int(meta.get("money", 0)),
					"stable": int(meta.get("stable", 0)), "champions": int(meta.get("champions", 0))}
	var data: Dictionary = _read_save_data(path)
	if data.is_empty(): return {}
	var stable = 0
	var champs = 0
	for b in data.get("boxers", []):
		if bool(b.get("mine", false)) and not bool(b.get("retired", false)): stable += 1
	champs = (data.get("champions", {}) as Dictionary).size()
	return {"save_name": String(data.get("save_name", "Career")), "week": int(data.get("week", 1)),
		"year": int(data.get("year", 2027)), "money": int(data.get("money", 0)),
		"stable": stable, "champions": champs}

## --- v3.5 save export/import -------------------------------------------
## One portable JSON bundle: every slot file (binary save, base64) plus its
## meta sidecar. Fighter library, custom boxers, settings and icon image
## data all live inside the slot saves, so they travel with the bundle.
static func validate_save_bytes(raw: PackedByteArray) -> bool:
	if raw.size() < 8: return false
	if raw.slice(0, 4).get_string_from_ascii() == "CNV8":
		var orig = raw.decode_u32(4)
		if orig <= 0 or orig > 200_000_000: return false
		var v: Variant = bytes_to_var(raw.slice(8).decompress(orig, FileAccess.COMPRESSION_ZSTD))
		return typeof(v) == TYPE_DICTIONARY and v.has("boxers")
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	return typeof(parsed) == TYPE_DICTIONARY and parsed.has("boxers")

static func export_bundle(slot_paths: Array, version: String) -> Dictionary:
	var slots: Array = []
	for i in slot_paths.size():
		var path = String(slot_paths[i])
		if not FileAccess.file_exists(path): continue
		var f = FileAccess.open(path, FileAccess.READ)
		if f == null: continue
		var raw = f.get_buffer(f.get_length()); f.close()
		var meta = ""
		if FileAccess.file_exists(path + ".meta"):
			var mf = FileAccess.open(path + ".meta", FileAccess.READ)
			if mf != null: meta = mf.get_as_text(); mf.close()
		slots.append({"slot": i, "summary": slot_summary(path),
			"save_b64": Marshalls.raw_to_base64(raw), "meta": meta})
	return {"format": "canvas-boxing-export", "format_version": 1,
		"game_version": version, "slots": slots}

static func parse_export_bundle(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY: return {"ok": false, "reason": "Not a CANVAS export file (invalid JSON)."}
	if String(parsed.get("format", "")) != "canvas-boxing-export":
		return {"ok": false, "reason": "Not a CANVAS export file."}
	if int(parsed.get("format_version", 0)) > 1:
		return {"ok": false, "reason": "Export was made by a newer version of CANVAS. Update the game first."}
	var slots: Array = parsed.get("slots", [])
	if slots.is_empty(): return {"ok": false, "reason": "Export contains no save slots."}
	for s in slots:
		if typeof(s) != TYPE_DICTIONARY: return {"ok": false, "reason": "Corrupt slot entry in export."}
		var raw = Marshalls.base64_to_raw(String(s.get("save_b64", "")))
		if not validate_save_bytes(raw):
			return {"ok": false, "reason": "Slot %d in the export is corrupt or not a CANVAS save." % (int(s.get("slot", 0)) + 1)}
	return {"ok": true, "bundle": parsed}

static func apply_export_bundle(bundle: Dictionary, slot_paths: Array) -> Dictionary:
	var written: Array = []
	for s in bundle.get("slots", []):
		var idx = int(s.get("slot", -1))
		if idx < 0 or idx >= slot_paths.size(): continue
		var raw = Marshalls.base64_to_raw(String(s.get("save_b64", "")))
		if not validate_save_bytes(raw): continue
		var path = String(slot_paths[idx])
		var f = FileAccess.open(path, FileAccess.WRITE)
		if f == null: continue
		f.store_buffer(raw); f.close()
		var meta = String(s.get("meta", ""))
		if meta != "":
			var mf = FileAccess.open(path + ".meta", FileAccess.WRITE)
			if mf != null: mf.store_string(meta); mf.close()
		written.append(idx)
	return {"ok": not written.is_empty(), "written": written}

func load_game(path: String = "user://canvas_slot1.json") -> bool:
	var data: Dictionary = _read_save_data(path)
	if data.is_empty(): return false
	_invalidate_caches(); _index_dirty = true
	week = int(data.get("week", 1)); year = int(data.get("year", 2026)); money = int(data.get("money", 0))
	gym_name = String(data.get("gym_name", "Canvas Gym")); next_id = int(data.get("next_id", 10000))
	save_name = String(data.get("save_name", "Career"))
	news = data.get("news", []); boxers = data.get("boxers", [])
	cards = data.get("cards", [])
	tournaments = data.get("tournaments", [])
	mandatories = data.get("mandatories", {})
	tournament_counter = int(data.get("tournament_counter", 0))
	oldest_champion = data.get("oldest_champion", {"name": "", "age": 0, "div": ""})
	booked_bouts = data.get("booked_bouts", [])
	custom_belts = data.get("custom_belts", [])
	custom_venues = data.get("custom_venues", [])
	promoters = data.get("promoters", [])
	if promoters.is_empty(): _generate_promoters()
	offers = data.get("offers", [])
	# v1.5: normalise offer inbox fields from older saves
	var clean_offers: Array = []
	for o in offers:
		if typeof(o) != TYPE_DICTIONARY: continue
		o["id"] = int(o.get("id", 0)); o["mine_id"] = int(o.get("mine_id", -1))
		o["opp_id"] = int(o.get("opp_id", -1)); o["promoter_id"] = int(o.get("promoter_id", -1))
		o["purse"] = int(o.get("purse", 0)); o["weeks"] = int(o.get("weeks", 5))
		o["expires_abs"] = int(o.get("expires_abs", abs_week() + 3))
		o["kind"] = String(o.get("kind", "Superfight" if bool(o.get("superfight", false)) else "Bout"))
		o["rounds"] = int(o.get("rounds", 12 if bool(o.get("superfight", false)) else 8))
		o["venue"] = String(o.get("venue", "")); o["venue_flag"] = String(o.get("venue_flag", ""))
		o["stars"] = int(o.get("stars", 3)); o["stakes"] = o.get("stakes", [])
		o["from_name"] = String(o.get("from_name", "A promoter"))
		o["negotiations"] = int(o.get("negotiations", 0))
		o["short_notice"] = bool(o.get("short_notice", false))
		o["note"] = String(o.get("note", ""))
		if int(o.expires_abs) >= abs_week() and not by_id(int(o.mine_id)).is_empty() and not by_id(int(o.opp_id)).is_empty():
			clean_offers.append(o)
	offers = clean_offers
	next_bout_id = int(data.get("next_bout_id", 1))
	next_record_uid = int(data.get("next_record_uid", 1))
	credibility = float(data.get("credibility", 50.0))
	credibility_ledger = data.get("credibility_ledger", [])
	fighter_requests = data.get("fighter_requests", [])
	promises = data.get("promises", [])
	callouts = data.get("callouts", [])
	world_era = data.get("world_era", {})
	year_candidates = data.get("year_candidates", {})
	next_request_id = int(data.get("next_request_id", 1))
	apply_settings(data.get("settings", {}))
	ppv_counter = int(data.get("ppv_counter", 0))
	gym_level = int(data.get("gym_level", 1)); staff = data.get("staff", staff)
	broadcast = data.get("broadcast", broadcast); ticket_price = int(data.get("ticket_price", 50))
	hof_inducted = data.get("hof_inducted", []); fighter_library = data.get("fighter_library", [])
	saved_fightplans = []
	for saved_plan in data.get("saved_fightplans", []):
		if typeof(saved_plan) == TYPE_DICTIONARY:
			saved_fightplans.append(normalize_fightplan(saved_plan))
	if is_real_mode():
		# v1.9 ALL real: older Real saves carried generated fill. It goes.
		# Your own stable (signed/created men) is the only exception.
		var before_n = boxers.size()
		boxers = boxers.filter(func(b): return bool(b.get("real", false)) or bool(b.get("mine", false)))
		_index_dirty = true
		if boxers.size() < before_n:
			add_news("🌍 Real mode is now ALL real: %d generated fill fighters have left the sport. Every man you can sign is a real boxer." % (before_n - boxers.size()))
	for b in boxers:
		_normalise_boxer(b)
	_fix_name_nations()
	var repaired_rows = repair_record_symmetry()
	if repaired_rows > 0:
		add_news("📒 Record books reconciled: %d bout(s) that were missing from one man's record have been written onto both." % repaired_rows)
	regional_champions = {}
	for k in (data.get("regional_champions", {}) as Dictionary).keys():
		regional_champions[String(k)] = int(data.regional_champions[k])
	var migrated_17 = _migrate_to_17(data)
	champions = {}
	var old_format = false
	for k in (data.get("champions", {}) as Dictionary).keys():
		var v: Variant = data.champions[k]
		if typeof(v) == TYPE_DICTIONARY:
			for belt in v.keys():
				var holder = by_id(int(v[belt]))
				# Pre-1.7 champions follow their man to his new division.
				var nd = int(holder.div) if (migrated_17 and not holder.is_empty()) else int(k)
				if not champions.has(nd): champions[nd] = {}
				if not champions[nd].has(String(belt)):
					champions[nd][String(belt)] = int(v[belt])
		else:
			old_format = true
			champions[int(k)] = {"WCB": int(v)}
	if old_format or migrated_17:
		# Crown every missing belt so all 18 divisions have champions.
		# v1.1 single champion becomes WCB holder; other bodies crown top contenders
		for d in DIVISIONS.size():
			if not champions.has(d): champions[d] = {}
			var ranked = rankings(d)
			var idx = 1
			for body in bodies():
				if not champions[d].has(body) and ranked.size() > idx:
					champions[d][body] = ranked[idx].id
					idx += 1
			for ri in REGIONAL_BELTS.size():
				if ranked.size() > 11 + ri * 4:
					champions[d][REGIONAL_BELTS[ri]] = ranked[11 + ri * 4].id
	_ensure_champions()
	if regional_champions.is_empty():
		_crown_regional_champions()
	# rebuild belt lists from the champions table so they can never disagree
	for b in boxers:
		sync_belt_list(b)
		b.regional_belts = []
		for belt in REGIONAL_BELTS:
			if champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), belt) == int(b.id):
				b.regional_belts.append(belt)
		b.custom_belts = []
		for cb in custom_belts:
			if champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), String(cb.name)) == int(b.id):
				b.custom_belts.append(String(cb.name))
		for belt in b.belts + b.regional_belts + b.custom_belts:
			var key = "%s %s" % [belt, DIVISIONS[int(b.div)]]
			if not b.title_history.has(key):
				_record_title(b, belt, int(b.div))
	# v3.1h save repair: world champions / top-10 / World-circuit men
	# holding Regional/Intercontinental or circuit belts vacate them on
	# load, and the belts pass to the next eligible contenders.
	_minor_belt_sweep()
	for b in boxers:
		b.regional_belts = []
		for belt in REGIONAL_BELTS:
			if champion_of(champ_key(int(b.div), String(b.get("gender", "M"))), belt) == int(b.id):
				b.regional_belts.append(belt)
	# Drop bookings pointing at missing men; clear stale booked flags.
	var valid_bouts: Array = []
	for bout in booked_bouts:
		if not by_id(int(bout.a)).is_empty() and not by_id(int(bout.b)).is_empty():
			for k in ["id", "a", "b", "week_abs", "rounds", "promoter_id", "stars", "div", "bias_id"]:
				bout[k] = int(bout.get(k, 0))
			bout["purse_mult"] = float(bout.get("purse_mult", 1.0))
			valid_bouts.append(bout)
	booked_bouts = valid_bouts
	for b in boxers:
		if booked_bout_of(b).is_empty():
			b.booked_bout = -1; b.booked_opp = -1; b.booked_abs = 0
	repair_absurd_weights()
	repair_circuit_levels()
	ensure_local_scene()
	return true

## Crown any vacant belt (purge, migration, new body) from the rankings.
func _ensure_champions() -> void:
	for d0 in DIVISIONS.size() * 2:
		var d = d0 if d0 < DIVISIONS.size() else d0 - DIVISIONS.size() + 100
		if d >= 100 and String(settings.get("women", "Mixed cards")) == "Off": continue
		if not champions.has(d) or typeof(champions[d]) != TYPE_DICTIONARY: champions[d] = {}
		var ranked = rankings(d % 100, "", "F" if d >= 100 else "M")
		if ranked.is_empty(): continue
		for belt in bodies() + (["RING"] if is_real_world() else []) + REGIONAL_BELTS:
			var holder = by_id(champion_of(d, belt))
			# A holder from a neighbouring division is a cross-division
			# superfight champion, not a vacancy. Only empty or retired
			# holders get replaced.
			if holder.is_empty() or holder.retired:
				if REGIONAL_BELTS.has(belt):
					# v3.1h: only a man below world level may take it;
					# if none is eligible the belt stays vacant for now.
					champions[d].erase(belt)
					for cand in ranked:
						if _minor_eligible(cand):
							champions[d][belt] = cand.id
							if not cand.regional_belts.has(belt): cand.regional_belts.append(belt)
							_record_title(cand, belt, d)
							break
					continue
				var pick: Dictionary = ranked[0] if belt == "RING" else ranked[mini(2, ranked.size() - 1)]
				for cand in ranked:
					if not cand.retired and int(cand.banned_weeks) == 0 and (belt == "RING" or major_belts_of(cand).is_empty()):
						pick = cand
						break
				champions[d][belt] = pick.id
				_record_title(pick, belt, d)

## v1.7 migration: eight divisions become eighteen. Every man is
## redistributed by his actual weight (a 52kg "flyweight" is really a
## super flyweight), thin new divisions are filled with fresh pros,
## and circuit levels are assigned by standing. Your stable keeps its
## level; nobody in it is demoted to the regional circuit.
func _migrate_to_17(data: Dictionary) -> bool:
	if String(data.get("version", "")) in ["1.7", "1.8", "1.9", "1.9h", "1.9h2", "1.9h3", "2.0", "2.1", "3.0 Public", "3.1", "3.1h", "3.2", "3.3", "3.4", "3.5", "3.6", "3.7", "3.7h", "3.8", "3.8h", "3.9", "3.9h", "4.0", "4.1", "4.2", "4.2h", "4.3"]:
		return false
	for b in boxers:
		b.div = div_for_weight(float(b.weight_kg))
		b["region"] = region_of(String(b.nation))
	for cb in custom_belts:
		if int(cb.get("div", -1)) >= 0 and int(cb.div) < OLD_DIV_MAP.size():
			cb["div"] = OLD_DIV_MAP[int(cb.div)]
	for bout in booked_bouts:
		if int(bout.get("div", 0)) < OLD_DIV_MAP.size():
			bout["div"] = OLD_DIV_MAP[int(bout.get("div", 0))]
	for t in tournaments:
		if int(t.get("div", 0)) < OLD_DIV_MAP.size():
			t["div"] = OLD_DIV_MAP[int(t.get("div", 0))]
	var new_mand: Dictionary = {}
	for k in mandatories.keys():
		var parts = String(k).split(":")
		if parts.size() == 2 and int(parts[0]) < OLD_DIV_MAP.size():
			new_mand["%d:%s" % [OLD_DIV_MAP[int(parts[0])], parts[1]]] = mandatories[k]
	mandatories = new_mand
	# Fill the new divisions so every class has a living rankings list.
	for d in DIVISIONS.size():
		var have = 0
		for b in boxers:
			if int(b.div) == d and not b.retired: have += 1
		var target = int(DIV_POOL[d]) - 4
		if is_real_mode() or is_real_journeymen_mode(): target = have # no uncapped generated fill
		while have < target:
			var nb = make_boxer(d, rng.randf_range(0.05, 0.92), rng.randi_range(19, 36))
			for body in bodies() + ["RING"]:
				nb.body_points[body] = float(nb.points) + rng.randf_range(-18.0, 18.0)
			boxers.append(nb)
			have += 1
	for d in DIVISIONS.size():
		var ranked_all = rankings(d)
		for i in ranked_all.size():
			var frac = float(i) / float(maxi(1, ranked_all.size()))
			var lvl = 3 if frac < 0.35 else (2 if frac < 0.55 else (1 if frac < 0.78 else 0))
			if bool(ranked_all[i].get("mine", false)):
				lvl = maxi(lvl, 2)
			ranked_all[i].circuit = lvl
	add_news("🗺️ The sport expands to eighteen weight classes, bridgerweight included, and regional circuits open in every corner of the world. Rankings have been redrawn by weight.")
	return true

## Hotfix 1.3h migration: older saves can hold AI boxers whose name came
## from a different nation's pool than their flag (brother generation kept
## the wrong first name). Rename the mismatched parts from the correct
## pool, preserving records. Player-created fighters (mine) keep whatever
## name Long gave them. Brothers are forced to one nation + surname.
func _fix_name_nations() -> void:
	for b in boxers:
		if bool(b.get("mine", false)) or bool(b.get("real", false)) or String(b.get("gender", "M")) == "F": continue
		if not NAME_POOL.has(String(b.nation)):
			b.nation = String(NATIONS[rng.randi() % NATIONS.size()])
		var pool: Dictionary = NAME_POOL[String(b.nation)]
		var first = first_of(String(b.name))
		var last = surname_of(String(b.name))
		if not pool.first.has(first): first = random_first(String(b.nation))
		if not pool.last.has(last): last = random_surname(String(b.nation))
		b.name = first + " " + last
		for h in b.history:
			if int(h.get("opp_id", -1)) == -1 and not h.has("opp_nation"):
				for n in NATIONS:
					if name_matches_nation(String(h.get("opp_name", "")), String(n)):
						h["opp_nation"] = n
						break
	for b in boxers:
		if int(b.brother_id) == -1 or int(b.id) > int(b.brother_id): continue
		var bro = by_id(int(b.brother_id))
		if bro.is_empty(): continue
		if bool(b.get("mine", false)) or bool(bro.get("mine", false)): continue
		if bool(b.get("real", false)) or bool(bro.get("real", false)): continue
		bro.nation = b.nation
		bro["region"] = region_of(String(b.nation))
		var pool2: Dictionary = NAME_POOL[String(b.nation)]
		var bro_first = first_of(String(bro.name))
		if not pool2.first.has(bro_first): bro_first = random_first(String(b.nation))
		bro.name = bro_first + " " + surname_of(String(b.name))

func _normalise_boxer(b: Dictionary) -> void:
	# migrate older saves and JSON float conversion
	var defaults = {"ncs": 0, "weight_kg": 70.0, "diet": "Balanced", "history": [],
		"opinions": {}, "brother_id": -1, "ped_using": false, "ped_weeks": 0,
		"banned_weeks": 0, "tests_passed": 0, "dominant_hand": "Left",
		"height_cm": 175.0, "reach_cm": 178.0, "commitment": 60, "belts": [],
		"regional_belts": [], "title_history": {}, "accolades": [],
		"earnings_year": 0, "earnings_prev": 0, "attr_delta": {}, "body_points": {},
		"year_wins": 0, "year_kos": 0, "year_title_wins": 0, "awards": 0,
		"undisputed_divs": [], "tournament_wins": 0, "legacy_bonus": 0.0, "booked_bout": -1, "booked_opp": -1,
		"booked_abs": 0, "fights_year": 0, "last_fight_abs": -99, "promoter_id": -1,
		"custom_belts": [], "former_champion": false,
		"am_wins": 0, "am_losses": 0, "am_medal": "", "am_titles": 0, "pedigree": 0,
		"damage": 0.0, "training_injuries": 0, "unavailable_weeks": 0, "life_events": 0,
		"farewell": false, "forced_retirement": "", "investigated": false,
		"gender": "M", "camp": "Home gym", "sparring": "Club level", "cutman": 50, "hype": 0, "div_move_abs": -999, "weight_weeks_over": 0, "region": "", "circuit": 3, "circuit_wins": 0, "real": false, "real_name": "", "boxrec_points": -1.0, "free_agent_since": -1, "pro_since_abs": -1, "debut_year": 0, "residence": "", "birthplace": "", "icon_url": "", "icon_data": "", "generated_journeyman": false, "retired_abs": -1, "retirements": 0, "comebacks": 0, "comeback_rust": 0, "comeback_pending": false, "hof_eligible_abs": -1, "comeback_whisper_abs": -999, "natural_div": -1, "natural_kg": 0.0, "div_moves": 0}
	for k in defaults.keys():
		if not b.has(k): b[k] = defaults[k]
	if bool(b.get("retired", false)) and int(b.get("retirements", 0)) == 0:
		b["retirements"] = 1 # pre-3.6 save: retired at least once
	if not b.has("personality"):
		b["personality"] = {"aggression": int(b.attrs.get("aggression", 50)), "discipline": 50,
			"confidence": 50, "loyalty": 50, "temper": 50}
	for k in ["id","div","age","wins","losses","draws","kos","ncs","morale","fitness","potential","peak_age","injured_weeks","rest_weeks","earnings","appeal","contract_weeks","brother_id","ped_weeks","banned_weeks","tests_passed","commitment","earnings_year","earnings_prev","year_wins","year_kos","year_title_wins","awards","tournament_wins","booked_bout","booked_opp","booked_abs","fights_year","last_fight_abs","promoter_id","am_wins","am_losses","am_titles","pedigree","training_injuries","unavailable_weeks","life_events","circuit","circuit_wins"]:
		b[k] = int(b[k])
	if String(b.get("region", "")) == "": b["region"] = region_of(String(b.nation))
	if String(b.get("birthplace", "")) == "": b["birthplace"] = city_for(String(b.nation))
	if String(b.get("residence", "")) == "": b["residence"] = String(b["birthplace"])
	b.points = float(b.points)
	b.boxrec_points = float(b.get("boxrec_points", -1.0))
	if b.boxrec_points < 0.0: b.boxrec_points = seed_boxrec(b)
	b.free_agent_since = int(b.get("free_agent_since", -1))
	if int(b.get("promoter_id", -1)) == -1 and not bool(b.get("mine", false)) and b.free_agent_since == -1:
		b.free_agent_since = abs_week()
	b.weight_kg = float(b.weight_kg)
	if int(b.get("natural_div", -1)) < 0: b["natural_div"] = int(b.div)
	b["natural_div"] = clampi(int(b.natural_div), 0, DIVISIONS.size() - 1)
	if float(b.get("natural_kg", 0.0)) <= 0.0: b["natural_kg"] = float(b.weight_kg)
	b["div_moves"] = int(b.get("div_moves", 0))
	b.height_cm = float(b.height_cm)
	b.reach_cm = float(b.reach_cm)
	b.legacy_bonus = float(b.legacy_bonus)
	b.damage = float(b.get("damage", 0.0))
	for k in ATTRS:
		if not b.attrs.has(k): b.attrs[k] = 50
		b.attrs[k] = int(b.attrs[k])
	for k in EXT_ATTRS:
		if not b.attrs.has(k):
			b.attrs[k] = clampi(int(round(float(b.attrs.get("speed", 50)) * 0.7 + float(b.attrs.get("ring_iq", 50)) * 0.3)), 15, 99)
		b.attrs[k] = int(b.attrs[k])
	var bp = {}
	for body in bodies() + ["RING"]:
		bp[body] = float(b.body_points.get(body, b.points))
	b.body_points = bp
	var ad = {}
	for k in b.attr_delta.keys():
		ad[String(k)] = int(b.attr_delta[k])
	b.attr_delta = ad
	for key in b.title_history.keys():
		b.title_history[key]["times"] = int(b.title_history[key].get("times", 1))
		b.title_history[key]["defences"] = int(b.title_history[key].get("defences", 0))
	for k in PERSONALITY: b.personality[k] = int(b.personality.get(k, 50))
	var ops = {}
	for k in b.opinions.keys():
		ops[String(k)] = int(b.opinions[k])
	b.opinions = ops
	for h in b.history:
		h["opp_id"] = int(h.get("opp_id", -1))
		h["round"] = int(h.get("round", 0))
		h["week"] = int(h.get("week", 1))
		h["year"] = int(h.get("year", year))
		h["opp_w"] = int(h.get("opp_w", 0)); h["opp_l"] = int(h.get("opp_l", 0)); h["opp_d"] = int(h.get("opp_d", 0))
		h["rounds_total"] = int(h.get("rounds_total", maxi(int(h.round), 8)))
		if not h.has("venue"): h["venue"] = ""
		if not h.has("belts"): h["belts"] = ["Title"] if bool(h.get("title", false)) else []
		h["purse"] = int(h.get("purse", 0))
		if not h.has("scores"): h["scores"] = ""
		if not h.has("referee"): h["referee"] = ""
		h["stars"] = int(h.get("stars", 0))
		h["weight_kg"] = float(h.get("weight_kg", b.get("weight_kg", 0.0)))
		h["opp_weight_kg"] = float(h.get("opp_weight_kg", b.get("weight_kg", 0.0)))
		if not h.has("notes"): h["notes"] = ""
		if not h.has("venue_city"): h["venue_city"] = ""
	_ensure_v38(b)

## --- v3.0 Public -------------------------------------------------------
const FEMALE_FIRST := ["Katie","Amanda","Claressa","Mikaela","Alycia","Savannah","Delfine","Cecilia","Seniesa","Chantelle","Jessica","Natasha","Ebanie","Shadasia","Franchon","Mary","Holly","Layla","Ann","Christy","Lucia","Mia","Regina","Susi","Yessica","Kenia","Naoko","Momo","Etsuko","Tomoko"]
const CAMPS := ["Home gym","Altitude camp","Closed camp","Overseas camp","Luxury camp"]
const SPARRING := ["Club level","Prospect level","Contender level","Champion level"]
const BROADCAST_DEALS := [["Local TV",0],["Regional TV",4000],["National TV",15000],["Streaming platform",45000],["Global streamer",120000],["Saudi mega-deal",300000]]

func women_mode() -> String: return String(settings.get("women", "Mixed cards"))

static func women_rows() -> Array:
	var out: Array = []
	for row in WomenData.ROWS:
		var r = parse_real_row(String(row))
		if not r.is_empty(): out.append(r)
	return out

func _generate_women(rmode: String) -> void:
	if women_mode() == "Off": return
	var by_div: Dictionary = {}
	if rmode != "Generated":
		for r in women_rows():
			var age = year - int(r.birth)
			if int(r.debut) <= year + 2 and int(r.last) >= year - 1 and age >= 16 and age <= 46:
				var d = clampi(int(r.div), 0, 17)
				if not by_div.has(d): by_div[d] = []
				by_div[d].append(r)
	for d in DIVISIONS.size():
		var pool = int(WOMEN_POOL[d])
		var reals: Array = by_div.get(d, [])
		reals.sort_custom(func(x, y): return int(x.rating) > int(y.rating))
		var take = 0
		if rmode == "Real": take = reals.size()
		elif rmode == "Mixed": take = mini(reals.size(), pool)
		elif rmode == "Real + Journeymen": take = reals.size()
		for i in take:
			var wb = make_real_boxer(reals[i], year)
			wb["gender"] = "F"
			boxers.append(wb)
		if rmode == "Real + Journeymen":
			# Real women plus a capped generated club pool beneath them.
			var target_w = maxi(pool, reals.size() + 24)
			for i in maxi(0, target_w - take):
				boxers.append(make_journeyman(d, "F"))
		elif rmode != "Real":
			for i in maxi(0, pool - take):
				var tier = clampf(0.9 - float(i) / float(pool) + rng.randf_range(-0.08, 0.08), 0.02, 0.97)
				var wb2 = make_boxer(d, tier, rng.randi_range(19, 36))
				wb2["gender"] = "F"
				wb2["name"] = FEMALE_FIRST[rng.randi() % FEMALE_FIRST.size()] + " " + surname_of(String(wb2.name))
				wb2["height_cm"] = float(wb2.height_cm) - 8.0
				boxers.append(wb2)
	_index_dirty = true
	add_news("♀️ Women's boxing is %s: own divisions, own belts, %s." % ["on separate cards" if women_mode() == "Separate world" else "on mixed cards", "real champions and journeymen included" if rmode != "Generated" else "a full generated world"])

func _crown_women_champions() -> void:
	if women_mode() == "Off": return
	for d in DIVISIONS.size():
		var ranked = rankings(d, "", "F")
		if ranked.is_empty(): continue
		for i in ranked.size():
			var frac = float(i) / float(maxi(1, ranked.size()))
			ranked[i].circuit = 3 if frac < 0.4 else (2 if frac < 0.65 else 1)
			if is_generated_journeyman(ranked[i]):
				ranked[i].circuit = mini(int(ranked[i].circuit), 1)
		var key = champ_key(d, "F")
		champions[key] = {}
		# World title needs 10+ fights: crown only eligible women, else vacant.
		var eligible = ranked.filter(func(x): return total_fights(x) >= 10 and not is_generated_journeyman(x))
		for bi in bodies().size():
			if eligible.is_empty(): break
			var pick: Dictionary = eligible[mini(bi, eligible.size() - 1)]
			if bi > 0 and rng.randf() < 0.3: pick = eligible[0]
			champions[key][bodies()[bi]] = pick.id
			_award_belt(pick, bodies()[bi], key, true)
		if is_real_world() and not eligible.is_empty():
			champions[key]["RING"] = eligible[0].id
			_award_belt(eligible[0], "RING", key, true)
		for ri in REGIONAL_BELTS.size():
			var holder: Dictionary = ranked[mini(11 + ri * 4, ranked.size() - 1)]
			for cand in ranked.slice(10):
				if not is_champion(cand) and circuit_of(cand) < 3 and not is_generated_journeyman(cand) and not cand.regional_belts.has(REGIONAL_BELTS[ri]):
					holder = cand
					break
			champions[key][REGIONAL_BELTS[ri]] = holder.id
			if not holder.regional_belts.has(REGIONAL_BELTS[ri]): holder.regional_belts.append(REGIONAL_BELTS[ri])
			_record_title(holder, REGIONAL_BELTS[ri], key)

func press_conference(bout: Dictionary) -> Dictionary:
	var a = by_id(int(bout.a)); var b = by_id(int(bout.b))
	if a.is_empty() or b.is_empty(): return {}
	var heat = int(a.personality.temper) + int(b.personality.temper) + int(a.personality.confidence) / 2
	var hype_gain = clampi(heat / 6 + rng.randi_range(0, 12), 2, 45)
	bout["hype"] = int(bout.get("hype", 0)) + hype_gain
	bout["presser_done"] = true
	a["hype"] = clampi(int(a.get("hype", 0)) + hype_gain / 2, 0, 100)
	b["hype"] = clampi(int(b.get("hype", 0)) + hype_gain / 2, 0, 100)
	var lines = ["%s promised to retire %s in front of the cameras.", "%s called %s a manufactured hype job. %s smiled for the photographers.", "Security stepped between %s and %s at the face-off.", "%s turned up in sunglasses and refused every question about %s."]
	var tmpl: String = lines[rng.randi() % lines.size()]
	var line = tmpl % ([a.name, b.name, b.name] if tmpl.count("%s") == 3 else [a.name, b.name])
	if heat > 150 and rng.randf() < 0.25:
		var shoved = b if rng.randf() < 0.5 else a
		shoved.injured_weeks = maxi(int(shoved.injured_weeks), 1)
		line += " A shove in the staredown left %s with a cut brow, one week to heal." % shoved.name
	add_news("🎤 PRESS CONFERENCE: %s Hype +%d, purses and gate rise." % [line, hype_gain])
	return {"hype": hype_gain, "line": line}

func weigh_in(bout: Dictionary) -> Dictionary:
	var out = {"missed": [], "fines": 0}
	bout["weighin_done"] = true
	for x in [by_id(int(bout.a)), by_id(int(bout.b))]:
		if x.is_empty(): continue
		var limit = float(DIV_LIMITS[int(x.div)])
		var over = float(x.weight_kg) - limit
		var miss_chance = 0.03 + maxf(0.0, over) * 0.25 + (0.06 if String(x.diet) == "Cheap & Cheerful" else 0.0) - (0.03 if int(staff.get("nutritionist", 0)) > 0 and bool(x.mine) else 0.0)
		if int(x.div) < 17 and rng.randf() < miss_chance:
			var lbs = rng.randf_range(0.4, 3.5)
			var fine = int(purse_for(by_id(int(bout.a)), by_id(int(bout.b))) * 0.2)
			out.missed.append(x.name); out.fines += fine
			if x.mine: money -= fine
			x.morale = clampi(int(x.morale) - 6, 0, 100)
			var stripped = ""
			if is_champion(x):
				_strip_title(x, "missed weight by %.1f lb" % lbs)
				stripped = " The belt is gone: a champion who misses weight is stripped."
			add_news("⚖️ WEIGH-IN: %s misses by %.1f lb. Fined £%d, fight goes ahead at catchweight.%s" % [x.name, lbs, fine, stripped])
	if out.missed.is_empty():
		add_news("⚖️ Weigh-in clean: both men on the limit, face-off tense but professional.")
	return out

func set_camp(b: Dictionary, camp: String, sparring: String) -> Dictionary:
	var costs = {"Home gym": 0, "Altitude camp": 25000, "Closed camp": 12000, "Overseas camp": 40000, "Luxury camp": 80000}
	var spar_costs = {"Club level": 0, "Prospect level": 6000, "Contender level": 18000, "Champion level": 45000}
	var cost = int(costs.get(camp, 0)) + int(spar_costs.get(sparring, 0))
	if b.mine and money < cost: return {"ok": false, "reason": "Not enough money for that camp."}
	if b.mine: money -= cost
	b["camp"] = camp; b["sparring"] = sparring
	return {"ok": true, "cost": cost}

func _camp_week(b: Dictionary) -> void:
	if int(b.booked_bout) == -1 or b.retired: return
	var spar = String(b.get("sparring", "Club level"))
	var lvl = SPARRING.find(spar)
	if lvl > 0 and rng.randf() < 0.012 * float(lvl):
		b.injured_weeks = maxi(int(b.injured_weeks), rng.randi_range(1, 3))
		b.training_injuries = int(b.get("training_injuries", 0)) + 1
		add_news("🥊 Sparring cut: %s was opened up by %s sparring and needs %d week(s)." % [b.name, spar.to_lower(), int(b.injured_weeks)])
	if String(b.get("camp", "")) == "Altitude camp" and rng.randf() < 0.3:
		b.attrs["stamina"] = clampi(int(b.attrs.stamina) + 1, 15, 99)
	if String(b.get("camp", "")) == "Closed camp":
		b.morale = clampi(int(b.morale) + 1, 0, 100)

func gate_for(a: Dictionary, b: Dictionary, capacity: int, price: int) -> int:
	_ensure_v38(a); _ensure_v38(b)
	var demand = 0.25 + float(bout_stars(a, b)) * 0.13 + float(int(a.get("hype", 0)) + int(b.get("hype", 0))) / 300.0
	demand *= era_gate_mult() * credibility_mult()
	demand *= 0.85 + float(int(a.pop_home) + int(b.pop_home)) / 650.0 # hometown heroes fill halls
	demand *= clampf(60.0 / float(maxi(10, price)), 0.35, 1.6)
	return int(float(capacity) * clampf(demand, 0.05, 1.0) * float(price))

func upgrade_gym(what: String) -> Dictionary:
	var costs = {"gym": 150000, "cutman": 60000, "physio": 70000, "nutritionist": 50000, "head_coach": 90000, "scout": 55000}
	var cost = int(costs.get(what, 0)) * (gym_level if what == "gym" else int(staff.get(what, 0)) + 1)
	if cost == 0 or money < cost: return {"ok": false, "reason": "Not enough money."}
	money -= cost
	if what == "gym": gym_level += 1
	else: staff[what] = int(staff.get(what, 0)) + 1
	add_news("🏋️ Gym investment: %s upgraded. Fighters feel it in camp, cuts and recovery." % what.replace("_", " "))
	return {"ok": true, "cost": cost}

func broadcast_offer() -> Dictionary:
	var idx = 0
	for i in BROADCAST_DEALS.size():
		if year >= 1970 + i * 11: idx = i
	if year >= 2020: idx = 5
	var deal: Array = BROADCAST_DEALS[idx]
	broadcast = {"deal": String(deal[0]), "weekly": int(deal[1]), "until_year": year + 3}
	add_news("📺 Broadcast deal signed: %s, £%d a week until %d." % [String(deal[0]), int(deal[1]), year + 3])
	return broadcast

func exhibition_fight(a: Dictionary, b: Dictionary) -> Dictionary:
	var f = new_fight(a, b, 8, [], {"exhibition": true, "kind": "Exhibition"})
	while not f.done:
		fight_round(f, ai_fightplan(f, a, b, 0), ai_fightplan(f, b, a, 1))
	var res = apply_result(f, false)
	add_news("🎭 EXHIBITION: %s vs %s, no record at stake, crowd entertained, gate shared." % [a.name, b.name])
	return res

## --- v3.6 retirement comebacks ---------------------------------------
## Retired fighters may come back: after a real layoff, older, slower,
## chin and timing dulled, ranking to re-earn, first fight back against
## a journeyman. Money and unfinished business pull them; age, damage
## and a second retirement push the other way. A life-changing injury
## retirement is final (sandbox unretire excepted).

func retirement_weeks(b: Dictionary) -> int:
	if not b.retired: return 0
	var ra = int(b.get("retired_abs", -1))
	if ra < 0: return 999 # pre-3.6 save: long retired, treat as eligible
	return maxi(0, abs_week() - ra)

## Can this retired man come back at all, and if not, why not?
func comeback_eligibility(b: Dictionary) -> Dictionary:
	if b.is_empty() or not b.retired:
		return {"ok": false, "reason": "Not retired."}
	if String(b.get("forced_retirement", "")) != "":
		return {"ok": false, "reason": "Doctors ended %s's career with a life-changing injury. No comeback, at any price." % b.name}
	if int(b.age) > 52:
		return {"ok": false, "reason": "%s is %d. The comeback window has closed." % [b.name, int(b.age)]}
	var layoff = retirement_weeks(b)
	if layoff < 26:
		return {"ok": false, "reason": "%s only retired %d weeks ago. A comeback needs at least six months away first." % [b.name, layoff]}
	if int(b.get("retirements", 0)) >= 2 and int(b.age) >= 34:
		return {"ok": false, "reason": "%s has already retired twice. The second one is final." % b.name}
	return {"ok": true, "reason": "", "layoff": layoff}

## How likely he is to say yes to a serious offer, 0..1.
func comeback_accept_chance(b: Dictionary) -> float:
	var layoff_y = float(mini(retirement_weeks(b), 520)) / 52.0
	var p = 0.30
	p += float(int(b.appeal)) / 400.0
	p += float(int(b.get("commitment", 50))) / 500.0
	if bool(b.get("former_champion", false)): p += 0.10
	if int(b.age) <= 32: p += 0.22
	elif int(b.age) <= 36: p += 0.10
	elif int(b.age) >= 45: p -= 0.22
	elif int(b.age) >= 41: p -= 0.12
	p -= layoff_y * 0.035
	p -= clampf(float(b.get("damage", 0.0)) * 0.002, 0.0, 0.18)
	if int(b.earnings) > 5000000: p -= 0.12 # rich men stay retired
	elif int(b.earnings) < 300000: p += 0.10 # bills bring men back
	if int(b.get("retirements", 0)) >= 2: p *= 0.25
	return clampf(p, 0.03, 0.92)

## A suitable first opponent back: journeyman, novice, losing record,
## or a thin-division man well below contender level.
func comeback_opponent_ok(comeback_man: Dictionary, opp: Dictionary) -> bool:
	if is_journeyman(opp) or is_generated_journeyman(opp): return true
	if total_fights(opp) < 8: return true
	if int(opp.wins) <= int(opp.losses) + 1: return true
	return rank_of(opp) > 15 and not is_champion(opp)

func find_comeback_opponent(b: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_score = -1e9
	for o in rankings(int(b.div), "", String(b.get("gender", "M"))):
		if o.id == b.id or o.mine or not available(o): continue
		if not comeback_opponent_ok(b, o): continue
		var sc = rng.randf_range(0.0, 10.0)
		if is_generated_journeyman(o): sc += 40.0
		elif is_journeyman(o): sc += 30.0
		if String(o.get("region", "")) == String(b.get("region", "")): sc += 8.0
		sc -= absf(float(overall(o)) - float(maxi(45, overall(b) - 18))) * 0.4
		if sc > best_score:
			best_score = sc; best = o
	return best

## The return itself: decline scaled by layoff and age, ranking points
## cut so the place is re-earned, rust for the first two fights back.
func _activate_comeback(b: Dictionary, purse: int, source: String) -> Dictionary:
	var layoff = retirement_weeks(b)
	var layoff_y = clampf(float(mini(layoff, 520)) / 52.0, 0.5, 10.0)
	var age_f = 1.0 + maxf(0.0, float(int(b.age) - 34)) * 0.06
	var drops = {
		"speed": 2.2, "footwork": 2.0, "reflexes": 2.6, "agility": 2.2,
		"hand_speed": 2.0, "stamina": 1.8, "chin": 1.6, "toughness": 1.2,
		"defence": 1.4, "guarding": 1.4, "dexterity": 1.2, "power": 0.5,
		"strength": 0.7, "jab": 0.8, "cross": 0.8, "hook": 0.8, "uppercut": 0.8}
	for k in drops.keys():
		if b.attrs.has(k):
			var drop = int(round(float(drops[k]) * layoff_y * age_f * rng.randf_range(0.7, 1.3)))
			if drop > 0:
				b.attrs[k] = maxi(15, int(b.attrs[k]) - drop)
				b.attr_delta[k] = int(b.attr_delta.get(k, 0)) - drop
	b.potential = mini(int(b.potential), overall(b) + 4)
	b.retired = false
	b.farewell = false
	b["comebacks"] = int(b.get("comebacks", 0)) + 1
	b["comeback_pending"] = true
	b["comeback_rust"] = 2
	b["hof_eligible_abs"] = -1 # active again: the HOF clock stops
	b.fitness = clampi(rng.randi_range(42, 62), 5, 100)
	b.morale = clampi(int(b.morale) + 15, 0, 100)
	b.rest_weeks = maxi(int(b.rest_weeks), 4) # a real camp first
	b.weight_kg = float(b.weight_kg) + layoff_y * rng.randf_range(0.4, 1.1)
	var cwr = div_weight_range(int(b.div))
	if int(b.div) < DIVISIONS.size() - 1:
		b.weight_kg = clampf(float(b.weight_kg), float(cwr[0]) + 0.2, float(cwr[1]) + 0.8)
	# Ranking re-earned: points and body points cut hard, BoxRec halved.
	b.points = float(b.points) * 0.35
	for body in bodies() + ["RING"]:
		b.body_points[body] = float(b.body_points.get(body, b.points)) * 0.35
	b["boxrec_points"] = float(b.get("boxrec_points", 0.0)) * 0.5
	if not bool(b.get("former_champion", false)):
		b.circuit = mini(circuit_of(b), 2)
	b["hype"] = clampi(int(b.get("hype", 0)) + 35, 0, 100)
	b.appeal = clampi(int(b.appeal) + 6, 0, 100)
	if purse > 0:
		b.earnings += purse
		b.earnings_year = int(b.earnings_year) + purse
	_invalidate_caches()
	var years_txt = "%.1f years" % layoff_y if layoff_y >= 1.0 else "%d weeks" % layoff
	add_news("🔙 COMEBACK: %s %s returns from retirement at %d after %s away (%s). Record %d-%d (%d KO). Slower, rusty, ranking to re-earn — first fight back will be a journeyman. One more run, or one fight too many?" % [flag_of(b.nation), b.name, int(b.age), years_txt, source, b.wins, b.losses, b.kos])
	add_news("🎤 PRESS: %s at the comeback press conference: \"%s\"" % [b.name, ["I missed the lights. I missed the work. Judge me after the first one.", "The money is good. The itch never left. Both things are true.", "I am not here for a farewell tour. I am here to see what is left."][rng.randi() % 3]])
	return {"ok": true, "purse": purse, "layoff": layoff}

## Player invites a retired fighter back (own man or a legend). He may
## refuse. force=true is for accepted offers, spontaneous returns, tests.
func comeback_offer(b: Dictionary, force: bool = false) -> Dictionary:
	var elig = comeback_eligibility(b)
	if not bool(elig.ok):
		if not force: add_news("🔙 %s" % String(elig.reason))
		return {"ok": false, "reason": String(elig.reason)}
	var purse = 100000 + int(b.appeal) * 4000
	if not force and rng.randf() > comeback_accept_chance(b):
		b.morale = clampi(int(b.morale) + 4, 0, 100)
		add_news("🔙 %s turns the comeback down. \"I retired for a reason. Ask me again when the money is silly.\"" % b.name)
		return {"ok": false, "reason": "%s refused the comeback." % b.name, "refused": true}
	var was_mine = bool(b.mine)
	var out = _activate_comeback(b, purse, "invited back by your gym" if was_mine else "lured back by your offer")
	if was_mine:
		money -= purse / 2 # camp and signing costs come out of the gym
		b.contract_weeks = maxi(int(b.contract_weeks), 78)
		b.promoter_id = -1
		b.free_agent_since = -1
	else:
		money -= purse # you paid for the legend's return
		if int(b.promoter_id) == -1:
			b.free_agent_since = abs_week()
	out["cost"] = purse / 2 if was_mine else purse
	return out

## Spontaneous CPU comebacks, checked monthly: a trickle, weighted to
## names people remember. Your own retired men never return unasked —
## they whisper, and the decision stays yours.
func _comeback_month() -> void:
	if week % 4 != 0: return
	# Whispers first: retired names back in the gym.
	if rng.randf() < 0.35:
		var whisper_pool = boxers.filter(func(x): return bool(x.retired) and int(x.appeal) > 62 and int(x.age) < 48 and bool(comeback_eligibility(x).ok) and abs_week() - int(x.get("comeback_whisper_abs", -999)) > 52)
		if not whisper_pool.is_empty():
			var leg: Dictionary = whisper_pool[rng.randi() % whisper_pool.size()]
			leg["comeback_whisper_abs"] = abs_week()
			if leg.mine:
				add_news("👀 %s, your retired fighter, is back in the gym and dropping hints. Invite him back from his Career tab if you want the comeback." % leg.name)
			else:
				add_news("👀 Comeback whispers: %s is back in the gym. A big enough offer could bring the legend back." % leg.name)
	# Then, rarely, one actually returns under a promoter.
	if rng.randf() > 0.22: return
	var pool: Array = []
	for b in boxers:
		if b.mine or not b.retired: continue
		if not bool(comeback_eligibility(b).ok): continue
		var w = 1.0 + float(int(b.appeal)) / 25.0
		if bool(b.get("former_champion", false)): w += 3.0
		if int(b.age) > 44: w *= 0.25
		if int(b.get("retirements", 0)) >= 2: w *= 0.15
		pool.append([b, w])
	if pool.is_empty(): return
	var total_w = 0.0
	for e in pool: total_w += float(e[1])
	var roll = rng.randf() * total_w
	var pick: Dictionary = {}
	for e in pool:
		roll -= float(e[1])
		if roll <= 0.0:
			pick = e[0]
			break
	if pick.is_empty(): pick = pool[0][0]
	if rng.randf() > comeback_accept_chance(pick): return
	var purse = 80000 + int(pick.appeal) * 3500
	_activate_comeback(pick, purse, "signed by a promoter for one more run")
	if not promoters.is_empty() and rng.randf() < 0.8:
		var pr: Dictionary = promoters[rng.randi() % promoters.size()]
		pick.promoter_id = int(pr.id)
		pick.contract_weeks = rng.randi_range(52, 104)
		pick.free_agent_since = -1
		if not (pr.stable as Array).has(int(pick.id)): (pr.stable as Array).append(int(pick.id))
	else:
		pick.promoter_id = -1
		pick.free_agent_since = abs_week()
	# Book the journeyman first fight back straight away if one is free.
	pick.rest_weeks = 0
	var opp = find_comeback_opponent(pick)
	if not opp.is_empty():
		book_bout(pick, opp, rng.randi_range(5, 8), "Comeback Fight", 1.6, int(pick.promoter_id))
	else:
		pick.rest_weeks = 4

## Hall of Fame: voted only after three years retired (or age 55+).
## Coming back stops the clock; the next retirement restarts it.
## Already-inducted men who return stay inducted.
func hof_eligible(b: Dictionary) -> bool:
	if not b.retired: return false
	if hof_inducted.has(b.name): return false
	var elig_abs = int(b.get("hof_eligible_abs", -1))
	if elig_abs >= 0 and abs_week() < elig_abs and int(b.age) < 55: return false
	return legacy_score(b) > 420.0

func hof_vote() -> Array:
	var inducted: Array = []
	for b in hall_of_fame():
		if not hof_eligible(b): continue
		if rng.randf() < 0.8:
			hof_inducted.append(b.name); inducted.append(b.name)
			b.accolades.append("Hall of Fame inductee (%d)" % year)
	if not inducted.is_empty():
		add_news("🏛️ HALL OF FAME ceremony: %s voted in by the writers, three years retired and finally eligible. Speeches, tears, old rivals embracing." % ", ".join(inducted))
	return inducted

func olympics() -> void:
	if year % 4 != 0: return
	var medals = ["Gold", "Silver", "Bronze"]
	for i in 6:
		var d = rng.randi() % 14
		var gender = "F" if women_mode() != "Off" and i >= 4 else "M"
		var nb = make_boxer(d, rng.randf_range(0.72, 0.96), rng.randi_range(19, 24))
		nb["gender"] = gender
		if gender == "F": nb["name"] = FEMALE_FIRST[rng.randi() % FEMALE_FIRST.size()] + " " + surname_of(String(nb.name))
		nb.wins = 0; nb.losses = 0; nb.kos = 0; nb.history = []
		nb.am_wins = rng.randi_range(80, 220); nb.am_losses = rng.randi_range(2, 18)
		nb.am_medal = medals[i % 3]; nb.pedigree = rng.randi_range(84, 98)
		nb["pro_since_abs"] = abs_week(); nb["free_agent_since"] = abs_week()
		boxers.append(nb)
		add_news("🏅 OLYMPICS %d: %s medallist %s %s turns pro at %s. Signable now, promoters circling." % [year, String(nb.am_medal), flag_of(nb.nation), nb.name, DIVISIONS[d]])
	_index_dirty = true

func import_real_fighter(name_query: String, mode: String = "Seeded") -> Dictionary:
	var q = name_query.strip_edges().to_lower()
	var found: Dictionary = {}
	var gender = "M"
	for r in real_rows():
		if String(r.name).to_lower() == q or String(r.name).to_lower().contains(q):
			found = r; break
	if found.is_empty():
		for r in women_rows():
			if String(r.name).to_lower() == q or String(r.name).to_lower().contains(q):
				found = r; gender = "F"; break
	if found.is_empty(): return {"ok": false, "reason": "No real fighter matching '%s' in the database." % name_query}
	for b in boxers:
		if String(b.name) == String(found.name) and bool(b.get("real", false)) and not b.retired:
			return {"ok": false, "reason": "%s is already in this career." % found.name}
	var nb = make_real_boxer(found, year)
	nb["gender"] = gender
	if mode == "0-0":
		nb.wins = 0; nb.losses = 0; nb.draws = 0; nb.kos = 0; nb.history = []; nb.earnings = 0
	nb["free_agent_since"] = abs_week(); nb["pro_since_abs"] = abs_week()
	for body in bodies() + ["RING"]: nb.body_points[body] = float(nb.points)
	boxers.append(nb); _index_dirty = true; _invalidate_caches()
	if mode != "0-0": _link_imported_records(nb)
	add_news("⭐ %s %s has been brought into this career at %s, %s. Free agent, signable now." % [flag_of(nb.nation), nb.name, DIVISIONS[int(nb.div)], "0-0" if mode == "0-0" else "record seeded to %d" % year])
	return {"ok": true, "boxer": nb}

func save_to_library(b: Dictionary) -> Dictionary:
	var copy = b.duplicate(true)
	copy.erase("booked_bout"); copy["mine"] = false; copy["promoter_id"] = -1
	fighter_library.append({"name": b.name, "from": save_name, "year": year, "boxer": copy})
	add_news("💾 %s saved to your fighter library. Import him into any career." % b.name)
	return {"ok": true, "size": fighter_library.size()}

func import_from_library(index: int) -> Dictionary:
	if index < 0 or index >= fighter_library.size(): return {"ok": false, "reason": "No such library fighter."}
	var entry: Dictionary = fighter_library[index]
	var nb: Dictionary = (entry.boxer as Dictionary).duplicate(true)
	nb["id"] = next_id; next_id += 1
	nb["mine"] = false; nb["promoter_id"] = -1; nb["retired"] = false
	nb["booked_bout"] = -1; nb["booked_opp"] = -1; nb["free_agent_since"] = abs_week()
	_normalise_boxer(nb)
	boxers.append(nb); _index_dirty = true; _invalidate_caches()
	_link_imported_records(nb)
	add_news("💾 %s imported from your fighter library (saved from %s). Free agent, signable now." % [nb.name, String(entry.get("from", "a previous career"))])
	return {"ok": true, "boxer": nb}

func history_fights() -> Array: return HistoryData.FIGHTS

func make_history_boxer(h: Dictionary, side: String) -> Dictionary:
	var div = int(h.div)
	var tier = clampf(float(int(h[side + "_rating"]) - 38) / 48.0, 0.05, 0.99)
	var b = make_boxer(div, tier, 28, String(h[side + "_nation"]) if NATIONS.has(String(h[side + "_nation"])) else "")
	b["name"] = String(h[side + "_name"]); b["nation"] = String(h[side + "_nation"])
	b["region"] = region_of(String(h[side + "_nation"]))
	var rec: Array = h[side + "_record"]
	b.wins = int(rec[0]); b.losses = int(rec[1]); b.draws = int(rec[2]); b.kos = int(rec[3])
	b.history = []
	b.attrs["power"] = int(h[side + "_power"]); b.attrs["speed"] = int(h[side + "_speed"]); b.attrs["chin"] = int(h[side + "_chin"])
	b["history_style"] = String(h[side + "_style"])
	b["gender"] = "F" if String(h.id).contains("taylor") else "M"
	return b

func _v3_week() -> void:
	# pressers/weigh-ins for booked bouts, fight-week injuries, camps,
	# broadcast money, Olympics, comeback whispers, HOF yearly.
	if int(broadcast.get("weekly", 0)) > 0 and year <= int(broadcast.get("until_year", 0)):
		money += int(broadcast.weekly)
	for bout in booked_bouts.duplicate():
		var weeks_out = int(bout.week_abs) - abs_week()
		if weeks_out == 3 and not bool(bout.get("presser_done", false)):
			press_conference(bout)
		if weeks_out == 1 and not bool(bout.get("weighin_done", false)):
			weigh_in(bout)
		if weeks_out == 1 and rng.randf() < 0.05:
			var x = by_id(int(bout.a)) if rng.randf() < 0.5 else by_id(int(bout.b))
			if not x.is_empty() and not x.mine:
				x.injured_weeks = maxi(int(x.injured_weeks), rng.randi_range(2, 6))
				add_news("🚑 FIGHT WEEK: %s is injured in camp. The bout is in danger, replacements are being called." % x.name)
				cancel_booking(bout, "%s injured in fight week." % x.name)
	for b in boxers:
		if b.mine: _camp_week(b)
		if int(b.get("hype", 0)) > 0 and week % 4 == 0: b["hype"] = maxi(0, int(b.hype) - 3)
	if week == 30: olympics()
	if week == 50: hof_vote()
	_comeback_month()
	# women CPU bouts keep their world moving (mixed cards share the card,
	# separate world runs its own dates in the same weekly sim).
	if women_mode() != "Off":
		var divs: Array = range(DIVISIONS.size()); divs.shuffle()
		var made = 0
		for d in divs:
			if made >= 10: break
			var pool: Array = []
			for b in rankings(d, "", "F"):
				if not b.mine and available(b) and int(b.fights_year) < activity_year_cap(): pool.append(b)
			if pool.size() < 2: continue
			var x: Dictionary = pool[rng.randi() % mini(12, pool.size())]
			var y = _pick_opponent(x, pool)
			if y.is_empty() or x.id == y.id: continue
			if book_bout(x, y, rng.randi_range(2, 7)).is_empty(): continue
			made += 1

## v3.1 signing-pool search over the rich world: name/nation text and/or
## division, free agents first, capped for UI speed.
func search_signable(query: String, div: int = -1, cap: int = 40) -> Array:
	var q = query.strip_edges().to_lower()
	var out: Array = []
	for b in boxers:
		if b.retired or b.mine or int(b.banned_weeks) != 0: continue
		if div != -1 and int(b.div) != div: continue
		if q != "" and not String(b.name).to_lower().contains(q) and not String(b.nation).to_lower().contains(q): continue
		out.append(b)
	out.sort_custom(func(x, y):
		var fx = 0 if is_free_agent(x) else 1
		var fy = 0 if is_free_agent(y) else 1
		return fx < fy if fx != fy else overall(x) > overall(y))
	return out.slice(0, cap)
