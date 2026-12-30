-- Weapon part and finish data for scripts/weapon_loadouts.luau. Generated: do not edit by hand.
--
-- Which slots each weapon of GTA VI 1.0.2.1 has, and which parts, colours and camos fit them.
-- VISE 1.2.1 has no call that lists this with slot types, so the table comes from the Kerosene
-- plugin that ships with VISE (bin/optional/kerosene.zip, v0.15.0-alpha), MIT licence:
--
--   MIT License
--
--   Copyright (c) 2026 ACDevkit and the Kerosene contributors (https://github.com/ACDevkit/Kerosene, https://kerosene.gg)
--
--   Permission is hereby granted, free of charge, to any person obtaining a copy
--   of this software and associated documentation files (the "Software"), to deal
--   in the Software without restriction, including without limitation the rights
--   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
--   copies of the Software, and to permit persons to whom the Software is
--   furnished to do so, subject to the following conditions:
--
--   The above copyright notice and this permission notice shall be included in all
--   copies or substantial portions of the Software.
--
--   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
--   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
--   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
--   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
--   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
--   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
--   SOFTWARE.
--
-- Everything is packed in strings and only the weapon that is looked at is unpacked, to keep
-- the script small in memory.

local Data = {}

-- What a slot is, by number.
Data.KINDS = {
    "Barrel",
    "Foregrip",
    "Grip",
    "Handguard",
    "Iron Sights",
    "Light / Laser",
    "Magazine",
    "Muzzle",
    "Optic",
    "Stock",
    "Camo Pattern",
    "Camo Option A",
    "Camo Option B",
    "Details Coating",
    "Details Color",
    "Accent Metal Coating",
    "Accent Metal Color",
    "Polymer Coating",
    "Polymer Color",
    "Primary Frame Coating",
    "Primary Frame Color",
    "Secondary Parts Coating",
    "Secondary Parts Color",
    "Wood Stain",
    "Weapon Finish",
    "Handle",
    "Trigger",
    "Polymer 2 Coating",
    "Polymer 2 Color",
    "Frame",
    "Magwell",
    "Slide",
    "Receiver",
    "Forend",
    "Pistol Grip",
    "Shell Holder",
    "Engraving",
    "Furniture",
}

-- Colours, coatings, stains and camos shared by many weapons: item~name;item~name;...
local PALETTES = {
    "5352DC23~Aluminum;87437E6F~Antique;3DCAF696~Battleship;702CE7DB~Battleship;68644323~Brick;37A91679~Cobalt;0C869DF3~Coyote;B66585B2~Coyote;8890F5AD~Dark Bronze;1376C388~Dirt;64543891~Dirt;592967D3~Dune;0578E2CA~Engine;A0123884~Engine;1C97D981~Foliage;22486EE9~Galaxy;3466FEB4~Glacier;FB2DC9AE~Gull;CC9B220F~Iron;A5E689E6~Lake;3E042C7E~Light Bronze;938C431A~Military;F56D4397~Military;920E9E16~Panther;3A6A8843~Plum;A45EC106~Ranger;B6030DA8~Raspberry;7C020E78~Red Fox;9E8F6CE4~Sapphire;06306A30~Shark;25DFEFF0~Sierra;2738DBD3~Stealth;25E3E860~Sunset;7C86E3B2~Teal;2E0E2B96~Titanium;E5D8CED5~Tungsten;76F34984~Wasabi;A511190F~Woodland",
    "7C395AEC~Aluminum;451DAE37~Antique;B3FA38E5~Battleship;FA5B17CF~Battleship;57DD623B~Brick;50763450~Cobalt;2516C51A~Coyote;9AA78C44~Coyote;66C46719~Dark Bronze;627920EB~Dirt;EF4E1945~Dirt;00C68EDE~Dune;34863EFC~Engine;C3A035D8~Engine;B7AAF019~Foliage;60C8AF3E~Galaxy;6F0E68D7~Glacier;811F19B9~Gull;74082171~Iron;9FC59D0D~Lake;B2CB95F1~Light Bronze;524CC7E1~Military;5816A76E~Military;4893E3A9~Panther;B5D0133D~Plum;90A5FF66~Ranger;A7C66592~Raspberry;1BB8FDC2~Red Fox;91E0C62A~Sapphire;7AA81557~Shark;2E50EE7C~Sierra;E969D86D~Stealth;EB0AA4EF~Sunset;C734E3D2~Teal;B2A3996C~Titanium;EAC27450~Tungsten;2CB9F5C5~Wasabi;F8F44060~Woodland",
    "E8BD15D8~Aluminum;C2224362~Antique;408D132D~Battleship;4BE59DFE~Brick;C45805D5~Cobalt;2ED4E036~Coyote;8355A9A7~Dark Bronze;93EA76B5~Dirt;B7875FA7~Dune;B3E64C55~Engine;D90682DB~Foliage;2C783514~Galaxy;5A55B18D~Glacier;CB4A9415~Gull;5AE70E85~Iron;1040C434~Lake;D655021E~Light Bronze;0051BD75~Military;060D3680~Panther;0159C9E4~Plum;59AC8777~Ranger;A63A0714~Raspberry;F15B1469~Red Fox;8B76DF25~Sapphire;4FA9D7E4~Shark;F10DDA39~Sierra;8E7D08D1~Stealth;D5F0575D~Sunset;899492AE~Teal;775C6DBD~Titanium;963F0C86~Tungsten;8EE411BB~Wasabi;983ABA6D~Woodland",
    "1FF63D70~Aluminum;4381DE55~Antique;1C2650D9~Battleship;2B920CC3~Brick;9F64B113~Cobalt;E331D53C~Coyote;04443666~Dark Bronze;4EE535EE~Dirt;9C9CA07A~Dune;51459CB0~Engine;38CE2D36~Foliage;63621413~Galaxy;A438E347~Glacier;D171D05C~Gull;2A149939~Iron;3786C95E~Lake;CEE3900D~Light Bronze;87BBB301~Military;962344D2~Panther;28E135C4~Plum;D1764B08~Ranger;A20E9486~Raspberry;C9BB6DF1~Red Fox;86C3DF45~Sapphire;2A9F35F0~Shark;85D3F618~Sierra;57EDE785~Stealth;CAA89C5E~Sunset;776308A1~Teal;EF2C5137~Titanium;700223C8~Tungsten;81B889C5~Wasabi;5AF87F19~Woodland",
    "7803709A~Aluminum;F8A11653~Antique;E177AB10~Battleship;A4585FEA~Brick;5030FAA2~Cobalt;489BCFE8~Coyote;F81FD966~Dark Bronze;15964FAB~Dirt;33B3F374~Dune;92B61A2A~Engine;C6E507EC~Foliage;5DC4A1F7~Galaxy;EB2BA08F~Glacier;BE8A71BB~Gull;97F92D22~Iron;EE48331D~Lake;D19A8C5C~Light Bronze;0C4397B7~Military;EE29EF74~Panther;885F0F4F~Plum;52D8BAA6~Ranger;1E06C480~Raspberry;8AB15019~Red Fox;1154FDF5~Sapphire;FEE792EA~Shark;0FA18AA1~Sierra;6BA1F186~Stealth;18542E92~Sunset;816592E1~Teal;D38CA639~Titanium;783C72B1~Tungsten;DBA6B85B~Wasabi;8201864A~Woodland",
    "4883B236~Aluminum;01C4A3C6~Antique;B6AF465D~Battleship;4DD1A703~Brick;C6778481~Cobalt;47E84D4C~Coyote;D54E3A06~Dark Bronze;AD40141C~Dirt;95FD457E~Dune;A437E753~Engine;BBD4DBF3~Foliage;175581D8~Galaxy;65A41768~Glacier;BC3998EF~Gull;A1C542E0~Iron;CF8398CC~Lake;4DDC42D6~Light Bronze;1141D5D3~Military;C0102AEE~Panther;398446E0~Plum;32FE37CE~Ranger;CF773D47~Raspberry;FC96CD68~Red Fox;BD3269A2~Sapphire;865C9DA7~Shark;5BC86DE3~Sierra;F435BE65~Stealth;5D1DE56F~Sunset;0C923005~Teal;C01F61CA~Titanium;1C970640~Tungsten;591F5B96~Wasabi;55456BE8~Woodland",
    "3176642C~Abstract Paint Job;C9025D7B~American Angels;D4093504~American Frontier;171B255E~Autumn Stencil Camo;17F101FB~Back to Basics;6482F2D3~Badlands;F9F8C9A8~Bang Bang;61C632F9~Battle Storm;615FA19E~Behind Bars;3DCAE48B~Black Dazzle;1D27EDA6~Black Woodland Camo;A05055A1~Blood Marks;B4E1BD58~Blood Moon;FB999718~Blue Hexagon Camo;94D1F448~Born to be Free;71D31CC7~Bottom Feeder;199C3CE8~Bullet Proof;057B156D~Caution Tape;2A799672~Chalk Stripes;971F7709~Classic Jungle Camo;DE512F86~Classic Urban Camo;37B73160~Cobweb;6BFD15E7~Coniferous Forest;7A62A2BF~Cottonmouth;5398317B~Dazzle Me;366141E6~Dead Candy Fish;7559677A~Deepwater Camo;870D5079~Defenders;8A32E454~Desert Camo;C96B59B5~Digital Desert Camo;1EC03237~Disco Cat;3978368D~Dragon Skin;1578B627~Duck Hunter Camo;B2CB6230~Dune Camo;D310A2DA~Dusk Camo;140DC3A7~Earned Stripes;EF91C010~Electric Cheetah;C500917D~Elite Force;3F79B8DD~Fallout Forest Camo;885A869F~Fashion Camo;C7CF8F17~Game Room;B04FC8DF~Geometric Camo;34A03261~Giraffe Print;AA5BFA2D~Gold Topo Map;3DEB45C6~Golden Shower;7ADAAC20~Gritty Camo;C3675F0F~Hexagons;F5148F3F~Huntsman;18004190~Infected;2D08A2B5~Into The Wild;BFA9183E~Jaguar;FEB456F6~Jungle Camo;28FDC528~Jungle Fever;E366E1DD~Jungle Party;5D66D9FB~Kaleidoscope;989BEC6A~Leaf Stencil;2C070B41~Leonida Watersnake;45EF99DB~Manatees;EA8565E9~Marsh Hunter;86D41F9A~Maze;0F72B7F9~Midnight Camo;B74B315E~Midnight City Camo;A59F591A~Midwestern Forest;79A59198~Mono Dusk Camo;52403813~Mono Flecktarn;FB6570E7~Mono Tiger Stripe Camo;B4750076~Motherland;03D9110C~Multitarn Camo;5CB72230~Muted Fashion Camo;E77EE430~Narcos;02800726~Neon Burst;A4DC89F1~Neon Pop;05F32784~Night Camo;5A9458B8~Oasis;B655039B~Off-Road;0787790C~Orange Urban Camo;9D9B5556~ORCA;F859EDEE~Pink Camo;5A8C52F0~Pink Classic Camo;043DEDD7~Pink Topo Map;D85CE02C~Prestige;25E97D42~Protecting Your Rights;875D429F~Ragged Camo;AFE7220A~Ratface;039F5507~Raven;BFEAD64C~Restless;C954D7D0~Rugged Geometry;1C522540~Safari Camo;5CE5ADBB~Sandy Storm;5A99C8D6~Santo Capra;C7ADD0E4~Sea Krait;C1F292C3~Seaweed Camo;487A6752~Serpent;772A31F1~Sessanta Nove;BDF84EB6~Sharp Lines;9492BE29~Splinter Camo;CCBB0055~Spot On;E62F53EC~Spring is Coming;8118FF86~Star Camo;E8C6107B~Stencil Camo;B142F523~Sticky;4244F3C6~Summer Stencil Camo;21168E37~Summer Woodland Camo;0101EAFB~Swamp Camo;62BC7807~Tagged;60B03D92~The OG;83CB5017~Thrillbilly;8AE2284F~To Space and Beyond;2087F778~Transparent Camo;F3C67773~Transparent Hacked;F9D69413~Transparent Mischief;4C6FB916~Transparent Tropical;51B9222F~Triggered;36122A02~Tropical;89E405E7~Two-Tone Urban Camo;A3E0DEC4~Underground Camo;34D873F6~Urban Camo;87908951~Urban Legend;9D42C684~Urban Zebra;42197B1D~Veg Patch;FC63052B~Vice City Sunset;06270B67~Vintage Floral;C7469A6F~We Bite Back;62FAED88~We The People;77D7AFC6~Wet Dream;7F22329D~Wildwood;89B9EBED~Woodland Camo;4D070E24~Zaza;0C83C7A5~Zero Day",
    "",
    "33DE63F4~Black Oxide Treatment (Matte);C2FF5DBE~Bluing Treatment (Polished);226D712E~Brass Plating (Matte);FD2C3B09~Brass Plating (Polished);3DEDE7BB~Brass Plating (Satin);E5BFE173~Bronze Plating (Matte);E6D657AC~Bronze Plating (Polished);BC37A94E~Bronze Plating (Satin);A854CDBB~Browning Treatment (Matte);3BF3996A~Chrome Plating (Polished);6E673E46~Coatrez Gloss;D31F8092~Coatrez Matte;86868BAC~Coatrez Metallic;ACE0FF4C~Coatrez Metallic;48178758~Copper Plating (Matte);BF4E3220~Copper Plating (Polished);552D737F~Copper Plating (Satin);895B85D8~Glydon Coating (Gloss);EE6EB8DF~Glydon Coating (Matte);EFFF2DA7~Gold Plating (Matte);10ADA8F2~Gold Plating (Polished);7C6404F5~Gold Plating (Satin);703E9A18~Hard Anodized Coating (Matte);FEFD10A4~Iridescent Coating (Satin);5FDA3A1E~Nickel Boron Coating (Polished);8313A282~Oxalate Treatment (Matte);D98FCBF5~Stainless Steel (Matte);40A4E837~Stainless Steel (Polished);C34516C1~Stainless Steel (Satin);E4188249~Teclak Coating (Matte);44AF4105~Titanium Nitride Coating (Polished)",
    "6516E87D~Black Oxide Treatment (Matte);984D65C9~Bluing Treatment (Polished);281FF781~Brass Plating (Matte);85B10B87~Brass Plating (Polished);3E49CFBC~Brass Plating (Satin);8409E54C~Bronze Plating (Matte);98BAE716~Bronze Plating (Polished);79529696~Bronze Plating (Satin);A540EA36~Browning Treatment (Matte);C7FCDB08~Chrome Plating (Polished);08D62CF9~Coatrez Gloss;4FE8E2DF~Coatrez Matte;36F917B6~Coatrez Metallic;B40028F7~Coatrez Metallic;A2732165~Copper Plating (Matte);AFB2EB66~Copper Plating (Polished);3493F11D~Copper Plating (Satin);CB17A2D9~Glydon Coating (Gloss);6056294B~Glydon Coating (Matte);585ACC94~Gold Plating (Matte);7CB117E3~Gold Plating (Polished);D4945BB4~Gold Plating (Satin);F8502B6F~Hard Anodized Coating (Matte);B60E6AB5~Iridescent Coating (Satin);1DA44BB7~Nickel Boron Coating (Polished);CFEED58E~Oxalate Treatment (Matte);AE2D52D1~Stainless Steel (Matte);49BEC8F8~Stainless Steel (Polished);3807CE70~Stainless Steel (Satin);61C75A73~Teclak Coating (Matte);33C9BA59~Titanium Nitride Coating (Polished)",
    "ED0BA25D~Black Oxide Treatment (Matte);63C4E572~Bluing Treatment (Polished);BEC77083~Brass Plating (Matte);46CF7142~Brass Plating (Polished);FCF28B9A~Brass Plating (Satin);EB5D78A3~Bronze Plating (Matte);1396D48F~Bronze Plating (Polished);57A252F1~Bronze Plating (Satin);6180AF67~Browning Treatment (Matte);E2575A4A~Chrome Plating (Polished);E9898126~Coatrez Gloss;EDA7DF36~Coatrez Matte;947700F3~Coatrez Metallic;ACBD5FB5~Coatrez Metallic;A6E55239~Copper Plating (Matte);133682B2~Copper Plating (Polished);C644F1AF~Copper Plating (Satin);34AAF174~Glydon Coating (Gloss);988B4759~Glydon Coating (Matte);7CC2C1EA~Gold Plating (Matte);AFBD4838~Gold Plating (Polished);B24B8469~Gold Plating (Satin);B13BF2D4~Hard Anodized Coating (Matte);D217D669~Iridescent Coating (Satin);0B6ADB93~Nickel Boron Coating (Polished);B341FCD4~Oxalate Treatment (Matte);95017FA4~Stainless Steel (Matte);1B24390F~Stainless Steel (Polished);D33ED061~Stainless Steel (Satin);2C651AEE~Teclak Coating (Matte);17423C6E~Titanium Nitride Coating (Polished)",
    "DD8E932C~Black Oxide Treatment (Matte);8C4CF38C~Bluing Treatment (Polished);BE22CA57~Brass Plating (Matte);44105E91~Brass Plating (Polished);CEFB948E~Brass Plating (Satin);ED4D8CF4~Bronze Plating (Matte);B776EC38~Bronze Plating (Polished);AC82CF51~Bronze Plating (Satin);C36A2504~Browning Treatment (Matte);70E1805F~Chrome Plating (Polished);4D8B4D5F~Coatrez Gloss;D79DA045~Coatrez Matte;4584C959~Coatrez Metallic;90B6C3D3~Coatrez Metallic;E507793A~Copper Plating (Matte);B214FE9B~Copper Plating (Polished);F366BC7F~Copper Plating (Satin);9F1FF450~Glydon Coating (Gloss);BF40454B~Glydon Coating (Matte);6631F6D1~Gold Plating (Matte);C2198643~Gold Plating (Polished);6FCF1FF4~Gold Plating (Satin);93A05188~Hard Anodized Coating (Matte);CED8549C~Iridescent Coating (Satin);7FBBE37A~Nickel Boron Coating (Polished);2C7DC1DE~Oxalate Treatment (Matte);49063F0B~Stainless Steel (Matte);BF23B9B4~Stainless Steel (Polished);FD8488B3~Stainless Steel (Satin);A8638605~Teclak Coating (Matte);E94E89F3~Titanium Nitride Coating (Polished)",
    "08EBCE6B~Dark (Oiled);09C25673~Dark (Oiled);8FEA2F0A~Dark (Oiled);54C2FBEF~Dark (Varnished);E9140DCF~Dark (Varnished);F5C207DF~Dark (Varnished);1C187B1F~Extra Dark (Oiled);5076DD80~Extra Dark (Oiled);72E2F4F8~Extra Dark (Oiled);2E06F850~Extra Dark (Varnished);58DE841E~Extra Dark (Varnished);AECE1944~Extra Dark (Varnished);AC43E7BD~Light (Oiled);E8DE8E51~Light (Oiled);ED8A9E04~Light (Oiled);4A40B0DB~Light (Varnished);582C82C2~Light (Varnished);E26E8098~Light (Varnished);16CF6A32~Natural (Oiled);2B816636~Natural (Oiled);D2B0E851~Natural (Oiled);1442643F~Natural (Varnished);209A5D8F~Natural (Varnished);697B255F~Natural (Varnished);3704AA9C~Red (Oiled);9DF5CB21~Red (Oiled);EFD5A29A~Red (Oiled);038BA372~Red (Varnished);1243602D~Red (Varnished);25F81E5A~Red (Varnished)",
}

-- Weapon item -> base slot : standard base part | slot,kind,finish,palette;part~default~name;... | ...
local WEAPONS = {
    ["D20C3144"] = "CE7B3DBB:6B9F99FB|866A777A,1,0,0;3ADA1B5B~1~16.5\" Standard;CE2CC1FE~0~10.5\" Short;824F2A44~0~14.5\" Carbine|565486D5,2,0,0;7AB68482~0~Aftermath Tactical;88822019~0~Alpha Defense Compact;6FB59127~0~Treadbound Compact;B94FA45A~0~Treadbound Tactical|C61BF458,3,0,0;E491431A~1~Polymer;C2A9A855~0~Wood|4469D777,4,0,0;C9D3CE77~1~Standard Polymer;BB61E330~0~Standard Wood;77A8AA12~0~Tactical|9592A4EF,5,0,0;02B6274C~1~Standard;F8ACF68E~0~Aftermarket;867AC650~0~Folding|2DFE0234,6,0,0;6C462CEE~0~Aftermath Tactical;57890374~0~Brighthour Tactical|101FE2BE,7,0,0;BEFBA407~1~20-Round;856D321E~0~10-Round;AB6499DC~0~30-Round|8F2BFA46,8,0,0;FB5EE0D6~1~Flash Hider;D33F9F56~0~Aftermath Muzzle Brake;45CB688C~0~Aftermath Suppressor;FCDCF290~0~Deever Tech Muzzle Brake;37B0CC57~0~Deever Tech Suppressor;E16A3BAB~0~LAB Compensator|B610AD61,9,0,0;8CDDEDE0~0~Brighthour Holo;54E99652~0~Brighthour Micro;7B3D4A9F~0~Convert Holo;633032DF~0~Convert Micro;725DF018~0~Flexor 2x Fixed Zoom;1763698F~0~Flexor 3x Fixed Zoom;A2BEB528~0~Flexor Micro;E7ADD0FE~0~Flexor Red Dot;B0AC5103~0~Stiff Tip Micro;04280A02~0~Stiff Tip Ranger;1686AEBF~0~Stiff Tip Red Dot|D7E3F96B,10,0,0;472885B2~1~Standard Polymer;7EECC10B~0~Heavy;7B031D14~0~Light;91645FC2~0~Standard Wood|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|01690B77,25,1,0",
    ["D1882243"] = "1783A519:25A22ED2|893952CC,1,0,0;4A54C2BB~1~18.5\" Standard;7EE9F937~0~14.5\" Short|D84DCC82,2,0,0;95B43716~0~Aftermath Tactical;7E8508B8~0~Alpha Defense Compact;ED9250AB~0~Treadbound Compact;A3CBBD1F~0~Treadbound Tactical|C1E239D1,6,0,0;94602D95~0~Aftermath Tactical;E24E4970~0~Brighthour Tactical|5BF461BD,7,0,0;D24B3AA5~1~100-Round;09F9D96C~0~200-Round|23670BAE,8,0,0;C0BDD838~1~AdB Flash Hider;C4697C13~0~Aftermath Muzzle Brake;9633BD93~0~Aftermath Suppressor;47ED8325~0~Deever Tech Muzzle Brake;83F1190E~0~Deever Tech Suppressor;A109B554~0~Duke Flash Hider;8F4411C9~0~LAB Compensator|129E6131,9,0,0;C90B8B1F~0~Brighthour Holo;7E74BEAD~0~Brighthour Micro;DA252D52~0~Convert Holo;8C335A2A~0~Convert Micro;18ACBE3F~0~Flexor 2x Fixed Zoom;45F9B013~0~Flexor 3x Fixed Zoom;B7DDE8F1~0~Flexor Micro;096A15BF~0~Flexor Red Dot;499F8C76~0~Stiff Tip Micro;37F7F2DA~0~Stiff Tip Ranger;C5170D1E~0~Stiff Tip Red Dot|5A2D7964,10,0,0;7BFD7EB5~1~Standard;D86FF228~0~Light|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|216F7563,25,1,0",
    ["78F78BAD"] = "240E43D6:BD4CC99D|0685733C,1,0,0;4FCD4837~1~10.5\" Standard;E953AFEB~0~16\" Long|2B99CEE9,2,0,0;52B9BAA4~1~Standard;14F20FAC~0~Aftermath Tactical;1F342430~0~Alpha Defense Compact|126D51DC,26,0,0;01CE1635~1~Standard;19C66212~0~Integrated Optic;C3AFC9E7~0~Removal|A57AA164,5,0,0;FB877597~1~Standard;099C11C0~0~Aftermarket|96782F63,6,0,0;64E96CF1~0~Aftermath Tactical;8A62B7E3~0~Brighthour Tactical|6CB52305,7,0,0;FD54E5A5~1~30-Round;907ACD59~0~40-Round|11DF8310,8,0,0;76C78D85~1~Flash Hider;085E77E2~0~Aftermath Suppressor;F9AC5A7E~0~Deever Tech Suppressor;79AE92FF~0~Muzzle Brake|4B8C477A,9,0,0;23E84644~0~Brighthour Holo;F3024398~0~Brighthour Micro;BD02787A~0~Convert Holo;2744AC1C~0~Convert Micro;6C65FC44~0~Flexor Micro;6FAE7D22~0~Flexor Red Dot;5AD9592B~0~Stiff Tip Micro;7245024F~0~Stiff Tip Red Dot|611CBAF9,27,0,0;6C3BD892~1~Standard;D389CB9D~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5",
    ["A856495A"] = "733BBFF2:35403F5D|D774B7D6,25,1,0",
    ["A13BCF8E"] = "28C55020:5C7B1989|BD53ED9A,1,0,0;9B083A9C~1~11\" Standard;2CCAA71E~0~16.5\" Long;CBD9D028~0~7\" Short|0762CAE7,2,0,0;BFB9DCEE~0~Aftermath Tactical;E968304A~0~Alpha Defense Compact;246BA571~0~Treadbound Compact;DAAE91F8~0~Treadbound Tactical|FC830A40,3,0,0;E7BE1115~1~Standard;14956AC3~0~Straight|EFF157AB,4,0,0;CFCD58D8~1~Standard;B4F613BD~0~Long;59FFCFF5~0~Short|07EF6CF5,5,0,0;98AE8990~1~Standard;AA6E2D0F~0~Folding|4C3512CF,6,0,0;B1157C25~0~Aftermath Tactical;83D521A5~0~Brighthour Tactical|FF1A8F7C,7,0,0;57FB9924~1~30-Round Metal;F08BD2B2~0~20-Round Metal;0E1F0E30~0~20-Round Polymer;6A573DDB~0~30-Round Polymer;1A860E8D~0~40-Round Metal;24782271~0~40-Round Polymer|EB26E538,8,0,0;EA18E520~1~Flash Hider;6EB1A0DB~0~Aftermath Muzzle Brake;E6F7AF55~0~Aftermath Suppressor;64FE8D75~0~Deever Tech Muzzle Brake;D1B184C9~0~Deever Tech Suppressor;B78CB290~0~LAB Compensator;DC56C99C~0~Vom Feuer Muzzle Brake|F208C2F0,9,0,0;910AC650~0~Brighthour Holo;162DBE45~0~Brighthour Micro;A774730F~0~Convert Holo;205952A4~0~Convert Micro;C7D07A01~0~Flexor 2x Fixed Zoom;E421A649~0~Flexor 3x Fixed Zoom;EF669AE7~0~Flexor Micro;0B99700F~0~Flexor Red Dot;54A56563~0~Stiff Tip Micro;D4BD8258~0~Stiff Tip Ranger;F019B910~0~Stiff Tip Red Dot|F7E63D5E,10,0,0;4A0639B1~1~Standard;604F6643~0~Light|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|371BD6AD,25,1,0",
    ["29E48687"] = "89CBC678:9AFD79FB|F6EB36DA,25,1,0",
    ["665A20B5"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["8D6185FC"] = "4E4E82C8:D14DE608|6C9AA1B6,16,1,9|02474CD2,17,1,3|8CF182E6,24,1,13|543415B7,25,1,0",
    ["5EA6E528"] = "7FD4B26A:E3124708|369F6322,1,0,0;FA88DB8A~1~10\" Standard;DD72BC5B~0~8.5\" Short|017AB80B,4,0,0;E7C6E159~1~Standard;0AFD1EBB~0~Tactical|3C7F65B9,6,0,0;4324BF12~0~Aftermath Tactical;257183AC~0~Brighthour Tactical|C9D50F23,6,0,0;04069870~0~Aftermath Tactical;1AC7C5F2~0~Alpha Defense Compact;8FF858A5~0~Brighthour Compact;A1BAFC2A~0~Convert Compact;DDF4344B~0~Treadbound Compact|30CF1788,7,0,0;242BE9F9~1~20-Round;33572918~0~36-Round;29FE1666~0~50-Round|9ADAE7B0,9,0,0;C703F56B~0~Brighthour Holo;F6E2CCBC~0~Brighthour Micro;63052D27~0~Convert Holo;E4A12839~0~Convert Micro;0D7B4FFD~0~Flexor Micro;9CFB47DA~0~Flexor Red Dot;BB392B7A~0~Stiff Tip Micro;D9BAC15C~0~Stiff Tip Red Dot|69B0600C,10,0,0;8B1FC4EC~1~Standard;8EF369CF~0~Heavy;63D01389~0~Light;C7588786~0~Removed|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|E9A1B239,25,1,0",
    ["4969611C"] = "C486CE2B:B083398B|6C9AA1B6,16,1,9|02474CD2,17,1,3|8CF182E6,24,1,13|654C4C43,25,1,0",
    ["3B209582"] = "7AC9B65D:75C8891D|943031FA,2,0,0;998F165B~1~Deever Tech Tactical;750E4D52~0~Aftermath Tactical;A844B3C6~0~Alpha Defense Compact;65CA1937~0~Deever Tech Handstop;E7B0FB0A~0~Treadbound Compact|20DC7C72,6,0,0;AEB232B5~0~Aftermath Tactical;04DEDF11~0~Brighthour Tactical|38D5CDEF,7,0,0;545A541E~1~30-Round;66CC463E~0~20-Round;CD01394C~0~40-Round|64BE7F46,8,0,0;ACC192B1~0~Suppressor|4F65D71B,9,0,0;D109EFEC~0~Brighthour Holo;D915F0C2~0~Brighthour Micro;C231D23C~0~Convert Holo;EEE71C64~0~Convert Micro;05FBDEFF~0~Flexor Micro;D7287582~0~Flexor Red Dot;85E75ED4~0~Stiff Tip Micro;BAB3BC99~0~Stiff Tip Red Dot|BCA99C60,10,0,0;297672F9~1~Standard;C63E209B~0~Removed|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|D6EEFC4A,25,1,0",
    ["7115D13A"] = "DB6F4FA0:8A61AC9B|20D21CDC,2,0,0;E03724F3~0~Aftermath Tactical;D5840F8D~0~Alpha Defense Compact|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|7E181473,25,1,0",
    ["EC26DA4A"] = "C42B23AF:FC8CDCA8|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|195F086F,25,1,0",
    ["63701876"] = "5EA59A44:3CA840BD|907F4F9E,1,0,0;5BEE4058~1~Standard;4EB1A5DF~0~Heavy|A0372EEC,30,0,0;49EEA88B~1~Standard;9BA8CBFE~0~Tactical|2C3AF0A6,3,0,0;9B92B564~1~Standard Wood;8CFF983E~0~Modern Polymer;BADA9982~0~Modern Wood;847EABEB~0~Standard Polymer|C2ECD281,5,0,0;A500EB8E~1~Standard;E5C06049~0~Night Glow|C81B0D17,6,0,0;38F5754C~0~Brighthour Compact;134E29FE~0~Convert Compact|C5B5BC6F,7,0,0;08AC41C7~1~8-Round;6F27DDD5~0~10-Round;2F68482C~0~15-Round|DA4A8058,31,0,0;6AB4B4AD~0~Flared|F7503AE7,8,0,0;68553697~0~Aftermath Suppressor;91F589DF~0~Deever Tech Suppressor;40FA16B8~0~Duke Compensator;AC896DD5~0~Fugazi Compensator;7245794E~0~Muzzle Brake;4DC6B051~0~Thread Cap|E31B4727,9,0,0;EB644A7B~0~Brighthour Micro;669A40E5~0~Convert Micro;79C256CF~0~Flexor Micro;895DF602~0~Stiff Tip Micro|9F76B69D,32,0,0;C08D9253~1~Standard;D2E336FE~0~Modern|F14EB819,27,0,0;F1EEF8F5~1~Standard;2F54897F~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|0F64ECC0,25,1,0",
    ["298D4E30"] = "57D30765:CA5732BE|D63DF56E,1,0,0;276D19EB~1~16.5\" Standard;3BF0C2F2~0~10.5\" Short;EDA1A655~0~14.5\" Carbine;DBB90284~0~18\" Long;0D9EE64F~0~7\" Pistol|57515B88,2,0,0;53F74B88~0~Aftermath Tactical;82A128DB~0~Alpha Defense Compact;1C371202~0~Treadbound Compact;9308FFA4~0~Treadbound Tactical|19164E97,3,0,0;BFFA971C~1~Standard;CE3D33A1~0~Tactical|15CEBAD3,4,0,0;D4AFB193~1~Standard;F83A78A8~0~Classic;8A8D1D4B~0~Military;E5185264~0~Modern;2910C2CC~0~Tactical Carbine;2F384F1F~0~Tactical Long;4482F9B0~0~Tactical Midlength;390B62C5~0~Tactical Pistol|0B2C9AD2,5,0,0;87B76FAD~1~Standard;E33D26B3~0~Aftermarket;D102823E~0~Folding|908FD4AE,6,0,0;8D265C55~0~Aftermath Tactical;77D431B1~0~Brighthour Tactical|DFC84584,7,0,0;2B2BF784~1~30-Round Metal;58E0FEDB~0~20-Round Metal;468E5A36~0~20-Round Polymer;4FE8C0F5~0~30-Round Polymer;E353389D~0~40-Round Metal;D5149C20~0~40-Round Polymer|9D37D1A6,8,0,0;9BA8A4F5~1~Flash Hider;C0256DEE~0~Aftermath Muzzle Brake;F70AEB6B~0~Aftermath Suppressor;D87C9E58~0~Deever Tech Muzzle Brake;DCC9B6E9~0~Deever Tech Suppressor;89FA0198~0~LAB Compensator|A801CF6D,9,0,0;E3D4F124~0~Brighthour Holo;DA9C96B2~0~Brighthour Micro;799A1CB0~0~Convert Holo;43FA6974~0~Convert Micro;C46E2FAE~0~Flexor 2x Fixed Zoom;CEFBB8B9~0~Flexor 3x Fixed Zoom;FB226B37~0~Flexor Micro;D05623F7~0~Flexor Red Dot;7D4DEF8C~0~Stiff Tip Micro;8D379DBB~0~Stiff Tip Ranger;BAC978DE~0~Stiff Tip Red Dot|8B1087B1,33,0,0;39C3A142~1~Standard;0C05C5C7~0~Tactical|A6768E58,10,0,0;456F700D~1~Standard;0ACBC3F4~0~Heavy;0D4E3DF8~0~Light;5242F7D1~0~Removed|EEFA72F4,27,0,0;D56C1F76~1~Competition;03AAFBF3~0~Standard|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|B7CBACF8,25,1,0",
    ["63900E61"] = "31F89F84:BCD9891E|AC694091,1,0,0;DB385B42~1~4.5\" Standard;FBB67209~0~2.5\" Short;41BE9AC7~0~6.5\" Long|9B4AC63A,3,0,0;2337EDD4~1~Standard Wood;75959292~0~Modern Polymer;83F568A2~0~Modern Wood;F6F7D441~0~Standard Polymer|42FF17F1,5,0,0;6F9BD0BC~1~Standard;7BD095F6~0~Night Glow|DE429D2D,9,0,0;33ABBB3F~0~Brighthour Micro;055ADE9A~0~Convert Micro;7E669066~0~Flexor Micro;B0AC74F1~0~Stiff Tip Micro|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|7B90C335,25,1,0",
    ["B77A8708"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["BB98E9A9"] = "07258DB8:FA4D6775|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1",
    ["F6F083A9"] = "3339B2CD:8B6E8985|9A37E24F,2,0,0;9E322129~0~Aftermath Tactical;FCC1DE4F~0~Alpha Defense Compact;20A7651B~0~Treadbound Compact;F268089D~0~Treadbound Tactical|F169C2C6,8,0,0;449BB9D2~1~Flash Hider;565D5D55~0~Muzzle Brake;5AF60ACD~0~Suppressor|7DEBEF7D,9,0,0;517353FC~1~Convert 4-12x Variable Zoom;1129278F~0~Aftermath 3-9x Variable Zoom|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|272A9200,25,1,0",
    ["2F824957"] = "A09E1E6F:A10AB209|CBB11597,1,0,0;917CB083~1~22\" Standard;3923660B~0~20\" Short|1BD14ADC,2,0,0;4B70CABC~0~Aftermath Tactical;79BD2758~0~Alpha Defense Compact;C89D9ED4~0~Treadbound Compact;166FBA7B~0~Treadbound Tactical|100CB60C,8,0,0;41559EC9~1~Flash Hider;C434F4E4~0~Suppressor|56270167,9,0,0;DC1E3E4B~1~Aftermath 3-9x Variable Zoom;FA933EE2~0~Convert 4-12x Variable Zoom|D8985C8C,9,0,0|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|388005DA,25,1,0",
    ["29EB8AE0"] = "E21F83C8:F953C2DB|FE360A25,1,0,0;138EECE5~1~Standard;04D04F68~0~Heavy|098627D6,3,0,0;FDD6DB0F~1~Polymer;44D1492F~0~Wood|C2CE5BCB,5,0,0;896CEA4D~1~Standard;03BEC53F~0~Aftermarket|73103FB5,6,0,0;2A0726BC~0~Brighthour Compact;F7BA4217~0~Convert Compact|59BEEB31,7,0,0;2C987931~1~7-Round;BC5BAAD3~0~10-Round|ACF86385,9,0,0;926A6E30~0~Brighthour Micro;68959A87~0~Convert Micro;5D6D3BB4~0~Flexor Micro;4F279F29~0~Stiff Tip Micro|09195D59,27,0,0;9FADA6FD~1~Standard;51D00B43~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|9C95C555,25,1,0",
    ["1F1A340C"] = "71213E59:C3885855|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1",
    ["82ACE2D4"] = "4542510E:FA12E791|1AE03E54,25,1,0",
    ["300AEA9F"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["73C0E6BD"] = "04603BFB:33A00291|5B2F1205,2,0,0;20595BA2~0~Aftermath Tactical;3216FF1D~0~Alpha Defense Compact;AE90AA08~0~Treadbound Compact;7CD2468C~0~Treadbound Tactical|F54B0E11,34,0,0;D1F4B261~1~Wood;56A8BBCB~0~Aftermarket;21E3517E~0~Polymer;2C2966C9~0~Tactical|7BED779F,5,0,0;C0C11257~1~Standard;7E6C9BA8~0~Night Glow|91D5115B,6,0,0;9C49F7C1~0~Aftermath Tactical;3331A592~0~Brighthour Tactical|F52CD30E,8,0,0;13E3192F~0~Modified Choke;EAAFF938~0~Suppressor|126441A5,9,0,0;2086F623~0~Brighthour Holo;866B8B8C~0~Brighthour Micro;45E3C0DC~0~Convert Holo;7859EF69~0~Convert Micro;2EFD6825~0~Flexor Micro;87BF6552~0~Flexor Red Dot;221ECE68~0~Stiff Tip Micro;C4945EFB~0~Stiff Tip Red Dot|8DC06053,35,0,0;A657BDAF~1~Standard;8AA88651~0~Classic|DBB4E63C,36,0,0;B51E6208~0~Shell Holder|30472525,10,0,0;9102221D~1~Polymer;D3A5B7C4~0~Removed;FD9C4B8E~0~Wood|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|5DE11F9B,25,1,0",
    ["13A8DC79"] = "6A05D6BC:D7979509|1FAD91BB,1,0,0;47E8B229~1~19\" Standard;3BAE99B5~0~16.5\" Short|3272EEDB,8,0,0;EEAD0309~0~Aftermath Suppressor;246E6E8B~0~Deever Tech Suppressor|1360B058,9,0,0;C9A22553~1~Aftermath 3-9x Variable Zoom;77B7FB86~0~Convert 4-12x Variable Zoom|1FBDD9E9,33,0,0;6A28ED32~1~Standard;4BB7B050~0~Modern|7DC15439,33,0,0;EAC8528E~1~Standard;D84AAD93~0~Modern;1C9E3639~0~Tactical|5C17DA18,10,0,0;3968C3FA~1~Standard Wood;3391B84C~0~Modern Polymer;9C511527~0~Modern Wood;D9C532A7~0~Riser Polymer;29CE70C1~0~Riser Wood;958608F1~0~Standard Polymer|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|FEBD4DE6,25,1,0",
    ["F238661C"] = "8840974A:5E3316E5|C52DA6A6,1,0,0;C470AE9D~1~18\" Standard;E84AF651~0~22.5\" Long|5B2F1205,2,0,0;20595BA2~0~Aftermath Tactical;3216FF1D~0~Alpha Defense Compact;AE90AA08~0~Treadbound Compact;7CD2468C~0~Treadbound Tactical|F54B0E11,34,0,0;D1F4B261~1~Wood;56A8BBCB~0~Aftermarket;21E3517E~0~Polymer;2C2966C9~0~Tactical|7BED779F,5,0,0;C0C11257~1~Standard;7E6C9BA8~0~Night Glow|91D5115B,6,0,0;9C49F7C1~0~Aftermath Tactical;3331A592~0~Brighthour Tactical|13B596CF,7,0,0;07CA98B8~1~5-Round;64C8511F~0~10-Round;3187151C~0~8-Round|F52CD30E,8,0,0;13E3192F~0~Modified Choke;EAAFF938~0~Suppressor|126441A5,9,0,0;2086F623~0~Brighthour Holo;866B8B8C~0~Brighthour Micro;45E3C0DC~0~Convert Holo;7859EF69~0~Convert Micro;2EFD6825~0~Flexor Micro;87BF6552~0~Flexor Red Dot;221ECE68~0~Stiff Tip Micro;C4945EFB~0~Stiff Tip Red Dot|8DC06053,35,0,0;A657BDAF~1~Standard;8AA88651~0~Classic|DBB4E63C,36,0,0;B51E6208~0~Shell Holder|DAE7139A,10,0,0;FB6607A7~1~Standard Wood;0FC49ED1~0~Light;533C104D~0~Modular;B2C3A5F2~0~Padded Polymer;9C827970~0~Padded Wood;A5B75C47~0~Standard Polymer|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|8434E9E4,25,1,0",
    ["C24E18BF"] = "4542510E:FA12E791|1AE03E54,25,1,0",
    ["2E40179C"] = "8272885D:AFC4AB95|7D6DC864,1,0,0;9A6A41BF~1~22\" Standard|64F33302,2,0,0|456C2F82,34,0,0;B139CA1C~1~Polymer;5BAF210B~0~Wood|08666F6B,5,0,0;133F2640~1~Standard;150E12CB~0~Night Glow|32ABEC53,6,0,0;39FB7A3E~0~Aftermath Tactical;0FC225CC~0~Brighthour Tactical|7A03BC8C,8,0,0;433E203A~0~Modified Choke;153ADEB3~0~Suppressor|1CBB0A19,9,0,0;7168AF4E~0~Brighthour Holo;1164DE7A~0~Brighthour Micro;5B2282C2~0~Convert Holo;1F2C7A09~0~Convert Micro;5D09423C~0~Flexor Micro;4660E404~0~Flexor Red Dot;48C419AE~0~Stiff Tip Micro;F414BF6D~0~Stiff Tip Red Dot|5A55E8E9,33,0,0;253E19B9~1~Standard;32E43505~0~Tactical|3EB31EB3,36,0,0;E763247B~0~Shell Holder|700DE90D,10,0,0;FAAB9E05~1~Polymer;D58B8DB8~0~Wood|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|D66C8164,25,1,0",
    ["B46F4EFE"] = "8DD79903:DA862409|741525AB,1,0,0;505E4B62~1~Standard;EEC89F67~0~Heavy|E5120B4E,3,0,0;EE48726A~1~Polymer;BC8A0EEE~0~Wood|FCD39FE0,5,0,0;629F205A~1~Standard;D9E83DC4~0~Aftermarket|155872EB,7,0,0;5F5BC59F~1~30-Round;3C7FCAB1~0~15-Round;94A6BC7F~0~20-Round|6CAAF425,31,0,0;97083091~0~Flared|386173CC,8,0,0;9377E92E~1~Girardi Compensator;50C0E27C~0~Aftermath Suppressor;42B2465F~0~Deever Tech Suppressor;B7F4B227~0~Fugazi Compensator;AA86174A~0~Muzzle Brake;A95914E4~0~Thread Cap|7E6AC7CC,9,0,0;A4226C5F~0~Brighthour Micro;92DBC9D2~0~Convert Micro;8DB9ECC6~0~Flexor Micro;78DCC30C~0~Stiff Tip Micro|747EB7EB,32,0,0;67D95084~1~Standard;798CF3EB~0~Modern|D819B52F,27,0,0;8E5FDF83~1~Standard;5987EB56~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|68B97590,25,1,0",
    ["362C337E"] = "8FC3C407:C4EEF685|741525AB,1,0,0;505E4B62~1~Standard;EEC89F67~0~Heavy|ADD6759E,30,0,0;2AE4A682~1~Standard;03B35814~0~Tactical|E5120B4E,3,0,0;EE48726A~1~Polymer;BC8A0EEE~0~Wood|FCD39FE0,5,0,0;629F205A~1~Standard;D9E83DC4~0~Aftermarket|669AEEEE,6,0,0;01F12461~0~Brighthour Compact;1032C0E4~0~Convert Compact|155872EB,7,0,0;3C7FCAB1~1~15-Round;94A6BC7F~0~20-Round;5F5BC59F~0~30-Round|6CAAF425,31,0,0;97083091~0~Flared|386173CC,8,0,0;50C0E27C~0~Aftermath Suppressor;42B2465F~0~Deever Tech Suppressor;B7F4B227~0~Fugazi Compensator;9377E92E~0~Girardi Compensator;AA86174A~0~Muzzle Brake;A95914E4~0~Thread Cap|7E6AC7CC,9,0,0;A4226C5F~0~Brighthour Micro;92DBC9D2~0~Convert Micro;8DB9ECC6~0~Flexor Micro;78DCC30C~0~Stiff Tip Micro|747EB7EB,32,0,0;67D95084~1~Standard;798CF3EB~0~Modern|D819B52F,27,0,0;8E5FDF83~1~Standard;5987EB56~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|39A25E94,25,1,0",
    ["A4C51AAE"] = "2026EBBB:4BCA61CF|5FE04E87,2,0,0;807D0A04~0~Aftermath Tactical;EBE3E0D0~0~Alpha Defense Compact;068AC0CF~0~Treadbound Compact;FD8AAE9B~0~Treadbound Tactical|E5CAC313,4,0,0;D964E748~1~Standard;83263ACC~0~Tactical|BA065FBC,6,0,0;3D091B62~0~Aftermath Tactical;2B787839~0~Brighthour Tactical|CC7F06B8,8,0,0;6804493C~0~Modified Choke;44FB9C6F~0~Suppressor|D76422F8,9,0,0;79AB338C~0~Brighthour Holo;575FFEE9~0~Brighthour Micro;68159061~0~Convert Holo;691A225D~0~Convert Micro;B3B79AE6~0~Flexor Micro;C64FF80B~0~Flexor Red Dot;E2FF7975~0~Stiff Tip Micro;A2F43154~0~Stiff Tip Red Dot|A58ED36F,33,0,0;B82AF9A0~1~Standard;384679D9~0~Tactical|D0E25806,36,0,0;6168BFF0~0~Shell Holder|F1A766E4,10,0,0;BE1CE184~1~Standard;F3264B96~0~Light|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|BE91D0AD,25,1,0",
    ["218CBD7D"] = "36F489AD:14D0F57D|64F33302,2,0,0|456C2F82,34,0,0;B139CA1C~1~Polymer;5BAF210B~0~Wood|08666F6B,5,0,0;133F2640~1~Standard;150E12CB~0~Night Glow|32ABEC53,6,0,0;39FB7A3E~0~Aftermath Tactical;0FC225CC~0~Brighthour Tactical|7A03BC8C,8,0,0;433E203A~0~Modified Choke;153ADEB3~0~Suppressor|1CBB0A19,9,0,0;7168AF4E~0~Brighthour Holo;1164DE7A~0~Brighthour Micro;5B2282C2~0~Convert Holo;1F2C7A09~0~Convert Micro;5D09423C~0~Flexor Micro;4660E404~0~Flexor Red Dot;48C419AE~0~Stiff Tip Micro;F414BF6D~0~Stiff Tip Red Dot|5A55E8E9,33,0,0;253E19B9~1~Standard;32E43505~0~Tactical|3EB31EB3,36,0,0;E763247B~0~Shell Holder|760574E6,10,0,0;22A082D6~1~Polymer;A56CB0F0~0~Wood|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|D66C8164,25,1,0",
    ["0208AC5F"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["2B14D923"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["74FBF8D2"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["1D1EABBB"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["6D3C24F6"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["8A47693C"] = "6D6A06CF:D4CA8A71|6269CE3F,6,0,0;395FC448~0~Aftermath Tactical;1246F617~0~Brighthour Tactical|86540947,8,0,0;8FF7A1F3~0~Modified Choke;402D509C~0~Suppressor|1FD7EFE6,9,0,0;E234CFBD~0~Brighthour Holo;C68531B3~0~Brighthour Micro;EB51E1F7~0~Convert Holo;BBBB1C1F~0~Convert Micro;509A7F05~0~Flexor Micro;EE582BCD~0~Flexor Red Dot;6284A2E1~0~Stiff Tip Micro;C0C350A4~0~Stiff Tip Red Dot|D044D480,36,0,0;85BC28AC~0~Shell Holder|7BDAA6D8,10,0,0;74567EBF~1~Standard;A3C787A9~0~Removed|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|C5F6DA05,25,1,0",
    ["F2FB85F4"] = "44FDAD6B:A1BF5C2B|5BEA2223,2,0,0;64F77195~0~Aftermath Tactical;3A331C01~0~Alpha Defense Compact;B40E6D3C~0~Treadbound Compact;95E830F0~0~Treadbound Tactical|FC5EEACA,6,0,0;820BD926~0~Aftermath Tactical;68C8A6A0~0~Brighthour Tactical|40844537,8,0,0;FD93E77A~0~Aftermath Muzzle Brake;00E351C7~0~Aftermath Suppressor;4239F0C1~0~Deever Tech Muzzle Brake;133CF67A~0~Deever Tech Suppressor;D9E8A024~0~Duke Flash Hider;7F096F90~0~Goodwin Flash Hider;26E83A1E~0~LAB Compensator|52816AA4,9,0,0;E122606C~0~Brighthour Holo;8EFA1EB4~0~Brighthour Micro;0E64BAEC~0~Convert Holo;7CA879D1~0~Convert Micro;EAADC212~0~Flexor 2x Fixed Zoom;AC971C8D~0~Flexor 3x Fixed Zoom;87D64DEB~0~Flexor Micro;9C7FC896~0~Flexor Red Dot;9638EAB0~0~Stiff Tip Micro;8D5EAA54~0~Stiff Tip Ranger;C7489E2B~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|FD23BE73,25,1,0",
    ["1FEF3CBD"] = "D0685340:BA673DE7|06FF21B4,11,1,7|E52C5697,12,1,0|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|B01E621F,25,1,0",
    ["5DDF8E20"] = "482DBF8A:9021A6C9|06FF21B4,11,1,7|E52C5697,12,1,0|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5",
    ["B0942FB7"] = "27608C92:7DDB40FE|68CE64DA,1,0,0;33369E6D~1~4\" Standard;3B07612A~0~2.5\" Short;53F4B29C~0~6\" Long|B54315C0,3,0,0;DBEF5706~1~Wood;402460CA~0~Polymer;A2B46489~0~Rubber|E95FF760,5,0,0;98063D05~1~Standard;5D8CBB9C~0~Aftermarket|1A288661,9,0,0;12D2EDE0~0~Brighthour Micro;3899B971~0~Convert Micro;C1C930D7~0~Flexor Micro;977DDC41~0~Stiff Tip Micro|2BE9C133,27,0,0;7345A6A8~1~Standard;858ECB3A~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|9E0A999F,25,1,0",
    ["E685E32F"] = "96FAC192:B5704D02|9C36260F,1,0,0;EC3EDF2A~1~16\" Standard;8C469F6B~0~14\" Carbine|11B0C37F,2,0,0;9FD9A601~0~Aftermath Tactical;AF6C4526~0~Alpha Defense Compact;A6728ECB~0~Treadbound Compact;B4812AE8~0~Treadbound Tactical|F81C2155,4,0,0;FEF2B284~1~Standard;A6C09D9E~0~Tactical|B7F4F6F4,6,0,0;309CB2A9~0~Aftermath Tactical;549A5DD8~0~Brighthour Compact;403651DC~0~Brighthour Tactical;04F63E8D~0~Convert Compact|BB4493FA,7,0,0;F51C614F~1~17-Round;D600518E~0~24-Round;02D02F85~0~33-Round|39016E3E,8,0,0;A563F4ED~1~Thread Cap;D0D6E977~0~Aftermath Muzzle Brake;D4E0CEAB~0~Aftermath Suppressor;BF98C6FB~0~Deever Tech Muzzle Brake;7718131B~0~Deever Tech Suppressor;B157AA81~0~Flash Hider;9CA5811D~0~LAB Compensator|F51853B1,9,0,0;04FB457E~0~Aftermath 3-9x Variable Zoom;A31BD57B~0~Brighthour Holo;E29493A0~0~Brighthour Micro;914C31DC~0~Convert Holo;0FACEDD0~0~Convert Micro;FDFF618B~0~Flexor 2x Fixed Zoom;4A914336~0~Flexor 3x Fixed Zoom;98442E86~0~Flexor Micro;5723461F~0~Flexor Red Dot;456E08DB~0~Stiff Tip Micro;663CE452~0~Stiff Tip Ranger;FBAD0F34~0~Stiff Tip Red Dot|637963D4,35,0,0;B3EB9A47~1~Standard;34D51C0C~0~Tactical|932F7752,10,0,0;4894C49F~1~Standard;7C9FF641~0~Light;4F6A9BD7~0~Modular|AE14354A,27,0,0;4F824592~1~Standard;00EBA866~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|F8D41500,25,1,0",
    ["796A1F2A"] = "CCDA8282:0C7ED785|F7FBD35C,1,0,0;3F69A34E~1~8\" Standard;0574A516~0~8\" Heavy|547C6158,37,0,0;E9B2CF80~1~Standard;3DB9C836~0~Engraved|CE4ECCF2,38,0,0;F40C4569~0~Polymer;56481C72~0~Rubber;80D05EF3~0~Wood|E6DBA98B,9,0,0;F542FFDD~0~Aftermath 3-9x Variable Zoom;F7843C7A~0~Brighthour Micro;F6D43B1A~0~Convert Micro;1D83B41C~0~Flexor Micro;2EE4D6DE~0~Stiff Tip Micro|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|A9C24858,25,1,0",
    ["9A605B86"] = "6DB9C4EE:28DBDBE2|69CE2ADD,38,0,0;022B6EE0~1~Wood;5C7F1241~0~Polymer|43062157,35,0,0;C16D5888~1~Standard;E3951CCB~0~Tactical|499D1B91,10,0,0;9A68249D~1~Standard Wood;65B51DE1~0~Light;6EFC306F~0~Modular;87A41DEA~0~Standard Polymer|06FF21B4,11,1,7|E52C5697,12,1,0|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13",
    ["1CDD313E"] = "A4DBD8CA:F1ED4101|FB42D686,1,0,0;B7AF74ED~1~16\" Standard;816E086B~0~18\" Long|5F7B9511,2,0,0;88829F8D~0~Aftermath Tactical;712A70D9~0~Alpha Defense Compact;8C775ABC~0~Treadbound Compact;7E1DBE09~0~Treadbound Tactical|94E13DB5,3,0,0;13229DD1~1~Standard;20BB3902~0~Tactical|37CCA895,4,0,0;3B3EB55D~1~Standard;5D1B0B6F~0~Tactical|59B77B43,26,0,0;39DDC11D~1~Standard;BDB41DD7~0~Integrated Optic|C51809BB,6,0,0;6929C5A9~0~Aftermath Tactical;5EDC310E~0~Brighthour Tactical|DBD3CA8F,7,0,0;858771E4~1~30-Round Polymer;92526567~0~20-Round Metal;841B48F9~0~20-Round Polymer;3AF0DCB8~0~30-Round Metal;06B773C3~0~40-Round Metal;98901776~0~40-Round Polymer|480546E9,8,0,0;70092165~1~Hillinger Flash Hider;010404E1~0~Aftermath Muzzle Brake;23EA9F82~0~Aftermath Suppressor;30256323~0~Deever Tech Muzzle Brake;31C13B2F~0~Deever Tech Suppressor;E5884DEA~0~Duke Flash Hider;12D2287D~0~LAB Compensator|1CE22F73,9,0,0;A822D0DB~0~Brighthour Holo;63CFF8D5~0~Brighthour Micro;E7574F43~0~Convert Holo;5190D457~0~Convert Micro;88D2D81B~0~Flexor 2x Fixed Zoom;61141D6E~0~Flexor 3x Fixed Zoom;56B95BDD~0~Flexor Micro;7DC805E8~0~Flexor Red Dot;2C0F0689~0~Stiff Tip Micro;E821DA9A~0~Stiff Tip Ranger;F63E76D3~0~Stiff Tip Red Dot|D0C15A3B,10,0,0;7549AB39~1~Standard;5B8A77BB~0~Heavy|B89AF8B2,27,0,0;D197DFD3~1~Standard;DAEDF27F~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|633E4BE5,25,1,0",
    ["ACBF3E81"] = "79EACD20:388F0B4F|03D6567C,1,0,0;FF4DF941~1~20\" Standard;8E0A16BB~0~18\" Short|130043F4,38,0,0;18CFE777~1~Polymer;0979C8CB~0~Wood|F24CEFBB,38,0,0;68A0EF81~1~Wood;5570491C~0~Polymer|E1A080E9,7,0,0;23BE111D~1~20-Round;12F8EFAB~0~10-Round;00AD4B14~0~30-Round|14E01E0C,8,0,0;E060BE6E~1~Hillinger Flash Hider;17FAADA1~0~Aftermath Muzzle Brake;047BB728~0~Aftermath Suppressor;0548083C~0~Deever Tech Muzzle Brake;0F16CC5E~0~Deever Tech Suppressor;CE9C1AE5~0~Duke Flash Hider;E1D54157~0~LAB Compensator|0C099F66,9,0,0;F37E5781~0~Aftermath 3-9x Variable Zoom;68DDAE1F~0~Brighthour Holo;E6CC2AA6~0~Brighthour Micro;73C8C3F9~0~Convert Holo;B87F4E0D~0~Convert Micro;AC021A7D~0~Flexor 2x Fixed Zoom;D51E03B0~0~Flexor 3x Fixed Zoom;D415C88B~0~Flexor Micro;00078A6C~0~Flexor Red Dot;EAF1F643~0~Stiff Tip Micro;36C5F7E8~0~Stiff Tip Ranger;916FAD3A~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|6B369DC5,25,1,0",
    ["CF339C0D"] = "15CAB0CF:14212680|03D6567C,1,0,0;FF4DF941~1~20\" Standard;8E0A16BB~0~18\" Short|C3689853,2,0,0;224ADFE6~0~Aftermath Tactical;D00FBB71~0~Alpha Defense Compact;DE06D73F~0~Treadbound Compact;1735499B~0~Treadbound Tactical|E83ED135,6,0,0;D8219BCD~0~Aftermath Tactical;3CD7654B~0~Brighthour Tactical|E1A080E9,7,0,0;23BE111D~1~20-Round;12F8EFAB~0~10-Round;00AD4B14~0~30-Round|14E01E0C,8,0,0;17FAADA1~0~Aftermath Muzzle Brake;047BB728~0~Aftermath Suppressor;0548083C~0~Deever Tech Muzzle Brake;0F16CC5E~0~Deever Tech Suppressor;CE9C1AE5~0~Duke Flash Hider;E060BE6E~0~Hillinger Flash Hider;E1D54157~0~LAB Compensator|0C099F66,9,0,0;F37E5781~0~Aftermath 3-9x Variable Zoom;68DDAE1F~0~Brighthour Holo;E6CC2AA6~0~Brighthour Micro;73C8C3F9~0~Convert Holo;B87F4E0D~0~Convert Micro;AC021A7D~0~Flexor 2x Fixed Zoom;D51E03B0~0~Flexor 3x Fixed Zoom;D415C88B~0~Flexor Micro;00078A6C~0~Flexor Red Dot;EAF1F643~0~Stiff Tip Micro;36C5F7E8~0~Stiff Tip Ranger;916FAD3A~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|6B369DC5,25,1,0",
    ["6B992EEE"] = "71213E59:C3885855|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1",
    ["5875B5DC"] = "BE0CA251:8926A49B|B580DDAB,1,0,0;1F1E807F~1~Standard;55E4EE0B~0~Heavy|CFE1986B,30,0,0;FD17E8EA~1~Standard;EF4D4D55~0~Tactical|A22589B9,5,0,0;3BFF743D~1~Standard;DAB26DD0~0~Night Glow|2BED60DF,6,0,0;7FDAFDBC~0~Brighthour Compact;8D899919~0~Convert Compact|D1A2BAF4,7,0,0;82896332~1~17-Round;C341B5D9~0~20-Round;14A423CE~0~24-Round;8E1FB9A2~0~33-Round|35951902,31,0,0;DA1DA920~0~Flared|548C62F1,8,0,0;4CDD20B8~0~Aftermath Suppressor;A789560F~0~Deever Tech Suppressor;185FCFDA~0~Fugazi Compensator;E8E1F0DF~0~Klose Compensator;DE1ADB51~0~Muzzle Brake;FA359386~0~Thread Cap|1D0EFF0C,9,0,0;51E8FD87~0~Brighthour Micro;3FB2591A~0~Convert Micro;00F483A4~0~Flexor Micro;4D521C5E~0~Stiff Tip Micro|AC2FA8CB,32,0,0;2C5F7133~1~Standard;1E2CD4CE~0~Tactical|0A8F7D14,27,0,0;5FF0D82F~1~Standard;8A9E6FF7~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|18A2E7A5,25,1,0",
    ["58A6DAA2"] = "7E3A4EBE:C8A93DDC|B580DDAB,1,0,0;1F1E807F~1~Standard;55E4EE0B~0~Heavy|CFE1986B,30,0,0;FD17E8EA~1~Standard;EF4D4D55~0~Tactical|A22589B9,5,0,0;3BFF743D~1~Standard;DAB26DD0~0~Night Glow|2BED60DF,6,0,0;7FDAFDBC~0~Brighthour Compact;8D899919~0~Convert Compact|B5BAC46E,7,0,0;14A423CE~1~24-Round;8E1FB9A2~0~33-Round;7E5E1A1F~0~40-Round|35951902,31,0,0;DA1DA920~0~Flared|548C62F1,8,0,0;4CDD20B8~0~Aftermath Suppressor;A789560F~0~Deever Tech Suppressor;185FCFDA~0~Fugazi Compensator;E8E1F0DF~0~Klose Compensator;DE1ADB51~0~Muzzle Brake;FA359386~0~Thread Cap|1D0EFF0C,9,0,0;51E8FD87~0~Brighthour Micro;3FB2591A~0~Convert Micro;00F483A4~0~Flexor Micro;4D521C5E~0~Stiff Tip Micro|AC2FA8CB,32,0,0;2C5F7133~1~Standard;1E2CD4CE~0~Tactical|0A8F7D14,27,0,0;5FF0D82F~1~Standard;8A9E6FF7~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|18A2E7A5,25,1,0",
    ["01B42DD9"] = "20CBEDC5:7B0B69C1|B422CFEC,3,0,0;E4F12915~1~Standard Resin;8DDDFAF8~0~Classic;7124C186~0~Modern;D12ABBB8~0~Standard Polymer|A06E8236,7,0,0;D34CB9CA~1~30-Round Metal;7F9C1EE8~0~10-Round Metal;D10E1B60~0~20-Round Metal;8C30AB93~0~30-Round Polymer;9B29FE0B~0~40-Round Metal;5376EE76~0~40-Round Polymer|A0FF9C8C,8,0,0;FDA206A2~1~Flash Hider;224DCFF9~0~Aftermath Muzzle Brake;BF1579AD~0~Aftermath Suppressor;C460141B~0~Deever Tech Muzzle Brake;AF9EDAC0~0~Deever Tech Suppressor;2BDCE317~0~LAB Compensator|5D7CE839,9,0,0;18C1B17B~0~Brighthour Holo;6D9B07DD~0~Brighthour Micro;06F68DE5~0~Convert Holo;9B60E368~0~Convert Micro;9D4BE927~0~Flexor 2x Fixed Zoom;D08776A7~0~Flexor 3x Fixed Zoom;E76971D9~0~Flexor Micro;CEE0EA19~0~Flexor Red Dot;D91FD546~0~Stiff Tip Micro;DD660723~0~Stiff Tip Ranger;EBB3A3BE~0~Stiff Tip Red Dot|5630957F,27,0,0;30E2574A~1~Standard;756B4863~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|4D35FA02,25,1,0",
    ["62315124"] = "55C29E75:E0A915AD|7C007222,1,0,0;F19AFA3A~1~17\" Standard;7F5C15BE~0~12.5\" Short|89F4038B,2,0,0;441BE010~0~Aftermath Tactical;C386DEEC~0~Alpha Defense Compact;DC62E722~0~Treadbound Compact;CCB5C7C8~0~Treadbound Tactical|ECFAB70E,3,0,0;C38AF2B1~1~Standard;A1652EE2~0~Classic;8F1A8A4D~0~Modern;B4DFD55B~0~Resin|1A4FA682,4,0,0;1E3588D9~1~Standard;6C8B2583~0~Tactical|97AEF7D1,5,0,0;A082F909~1~Standard;32F39DEC~0~Aftermarket|291954C4,6,0,0;201D98A1~0~Aftermath Tactical;91DFFC24~0~Brighthour Tactical|3A0220BC,7,0,0;1FA0DF46~1~8-Round;0E4E3CA1~0~12-Round|23B49915,8,0,0;D2E3FFEC~1~Standard Choke;634D20C0~0~Muzzle Brake;D0517E67~0~Suppressor|97E4AA6B,9,0,0;4A4B65AE~0~Brighthour Holo;520B7BAF~0~Brighthour Micro;CB806816~0~Convert Holo;E749A62D~0~Convert Micro;E9D40D23~0~Flexor Micro;608F5DE7~0~Flexor Red Dot;568DE695~0~Stiff Tip Micro;D0653D95~0~Stiff Tip Red Dot|97848529,10,0,0;83105DA7~1~Standard;7434BFF0~0~Classic;66380051~0~Heavy;2D73099B~0~Light;F336A913~0~Modern|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|61AF0028,25,1,0",
    ["5DD5E66D"] = "055BAF0C:74890579|FA402287,1,0,0;AAED2F06~1~16\" Standard;0671660D~0~10\" Short;993F8BAB~0~12\" Carbine|B48F3761,2,0,0;6EE41779~0~Aftermath Tactical;30E39B81~0~Alpha Defense Compact;45634FD3~0~Treadbound Compact;8AF15AEE~0~Treadbound Tactical|B422CFEC,3,0,0;D12ABBB8~1~Standard Polymer;8DDDFAF8~0~Classic;7124C186~0~Modern;E4F12915~0~Standard Resin|E235AC22,4,0,0;021FACA8~1~Standard Polymer;E1E506CF~0~Modern;145B6BBB~0~Standard Wood;EF43A18C~0~Tactical|2015FC8A,5,0,0;A3C8248D~1~Standard;6FC18602~0~Aftermarket;E3CC556F~0~Tactical|9356FDC3,6,0,0;EECAB033~0~Aftermath Tactical;C5495D25~0~Brighthour Tactical|A06E8236,7,0,0;8C30AB93~1~30-Round Polymer;7F9C1EE8~0~10-Round Metal;D10E1B60~0~20-Round Metal;D34CB9CA~0~30-Round Metal;9B29FE0B~0~40-Round Metal;5376EE76~0~40-Round Polymer|39ADFA62,8,0,0;68F95D4F~1~Flash Hider;224DCFF9~0~Aftermath Muzzle Brake;BF1579AD~0~Aftermath Suppressor;C460141B~0~Deever Tech Muzzle Brake;AF9EDAC0~0~Deever Tech Suppressor;173639CA~0~Kozlov Muzzle Brake;2BDCE317~0~LAB Compensator|5D7CE839,9,0,0;18C1B17B~0~Brighthour Holo;6D9B07DD~0~Brighthour Micro;06F68DE5~0~Convert Holo;9B60E368~0~Convert Micro;9D4BE927~0~Flexor 2x Fixed Zoom;D08776A7~0~Flexor 3x Fixed Zoom;E76971D9~0~Flexor Micro;CEE0EA19~0~Flexor Red Dot;D91FD546~0~Stiff Tip Micro;DD660723~0~Stiff Tip Ranger;EBB3A3BE~0~Stiff Tip Red Dot|86E3A25B,10,0,0;A6845D23~1~Standard Wood;D14D7BEA~0~Heavy;327F35E0~0~Light;DA2FC475~0~Modern;D92E72FA~0~Standard Polymer|5630957F,27,0,0;30E2574A~1~Standard;756B4863~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|4D35FA02,25,1,0",
    ["6EE185AC"] = "9F690BD6:20E33E89|7D657720,38,0,0;00C691A4~1~Wood;B8508683~0~Polymer|A8CEF847,5,0,0;3B9E8AEE~1~Standard;77250ECF~0~Night Glow|944F088F,8,0,0;74664FD4~0~Modified Choke;C7EAA549~0~Suppressor|1AC39994,9,0,0;9020F307~0~Brighthour Holo;A9DACC64~0~Brighthour Micro;626E17A2~0~Convert Holo;B41CE0E8~0~Convert Micro;B71337D8~0~Flexor Micro;97B06D17~0~Flexor Red Dot;C5EDD58D~0~Stiff Tip Micro;B932301A~0~Stiff Tip Red Dot|904B2244,10,0,0;939011A3~1~Standard Wood;37F1FD05~0~Padded Polymer;8DAD100A~0~Padded Wood;48663C0C~0~Standard Polymer|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|F3BC16E9,25,1,0",
    ["DD26FA33"] = "AB6E01BD:6264C1DF|962C3979,1,0,0;D0095C5C~1~12\" Sawed|7D657720,38,0,0;00C691A4~1~Wood;B8508683~0~Polymer|1AC39994,9,0,0;9020F307~0~Brighthour Holo;A9DACC64~0~Brighthour Micro;626E17A2~0~Convert Holo;B41CE0E8~0~Convert Micro;B71337D8~0~Flexor Micro;97B06D17~0~Flexor Red Dot;C5EDD58D~0~Stiff Tip Micro;B932301A~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|F3BC16E9,25,1,0",
    ["9BFBEA47"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["517AB3F0"] = "4542510E:FA12E791|1AE03E54,25,1,0",
    ["7F0243FE"] = "E21F83C8:F953C2DB|FE360A25,1,0,0;138EECE5~1~Standard;04D04F68~0~Heavy|098627D6,3,0,0;FDD6DB0F~0~Polymer;44D1492F~0~Wood|C2CE5BCB,5,0,0;896CEA4D~1~Standard;03BEC53F~0~Aftermarket|73103FB5,6,0,0;2A0726BC~0~Brighthour Compact;F7BA4217~0~Convert Compact|59BEEB31,7,0,0;2C987931~1~7-Round;BC5BAAD3~0~10-Round|ACF86385,9,0,0;926A6E30~0~Brighthour Micro;68959A87~0~Convert Micro;5D6D3BB4~0~Flexor Micro;4F279F29~0~Stiff Tip Micro|09195D59,27,0,0;9FADA6FD~1~Standard;51D00B43~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|9C95C555,25,1,0",
    ["25DCBACC"] = "B1006D5E:45684902|B7E258B8,25,1,0",
    ["9FCAD864"] = "8F9ED57C:B20F551E|7337715E,1,0,0;AEFA0506~1~Standard;2140E992~0~Heavy|835411AC,5,0,0;4B27E3B3~1~Standard;5C76B3AD~0~Night Glow|B4E331E4,6,0,0;E9B02634~0~Brighthour Compact;D87983C7~0~Convert Compact|567AB941,7,0,0;54B980CF~1~17-Round;5C94611C~0~19-Round;D1E4AFC3~0~21-Round|4BFDEE3A,31,0,0;2CAB0800~0~Flared|CD6D48B3,8,0,0;BD2C032C~0~Aftermath Suppressor;2CFFE32A~0~Deever Tech Suppressor;BCE722EE~0~Fugazi Compensator;CE7CC619~0~Muzzle Brake;4A8B0948~0~Schlamm Compensator;732A8F72~0~Thread Cap|FFA045CD,9,0,0;C18F7831~0~Brighthour Micro;7BD36CBA~0~Convert Micro;B88E0972~0~Flexor Micro;2A496CE7~0~Stiff Tip Micro|4A23A3B0,32,0,0;BA33C783~1~Standard;0D116D3D~0~Vented|73104416,27,0,0;1F865C42~1~Standard;BA4691C4~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|D5FB1028,25,1,0",
    ["42A2194A"] = "DA649DB4:22B49BD0|55F8E085,1,0,0;644E96CB~1~7\" Standard;9745D31D~0~5.5\" Short;7149C682~0~9\" Integral Suppressor;169D84B4~0~9\" Long|0D6177DA,2,0,0;114BDF5F~0~Aftermath Tactical;1F847BD0~0~Alpha Defense Compact;4E07CA2F~0~Treadbound Compact;4194B149~0~Treadbound Tactical|1BFC5D88,6,0,0;E06ED93F~0~Aftermath Tactical;D2943D8A~0~Brighthour Tactical|361267D8,7,0,0;714B5153~1~30-Round;A0D56963~0~20-Round;F85866C0~0~40-Round|9858187F,9,0,0;8F2F8FAE~0~Brighthour Holo;BEF9001E~0~Brighthour Micro;0A128596~0~Convert Holo;F0C0E3AD~0~Convert Micro;76863305~0~Flexor Micro;0C13DBD0~0~Flexor Red Dot;C392CCED~0~Stiff Tip Micro;EE8220AD~0~Stiff Tip Red Dot|0A2FBFBF,10,0,0;3CFF68A3~1~Standard;61691D5A~0~Heavy;7DE6435A~0~Light;C2ECAAD7~0~Removed|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|45F37AEC,25,1,0",
    ["A96D4140"] = "2522B031:D964B0E1|B7349D3B,1,0,0;91A7607C~1~6\" Standard;25D19ECB~0~4\" Short;4EFA14F8~0~8\" Long|8504D67A,5,0,0;464AC00A~1~Standard;5DB7DDD0~0~Night Glow|CB84BCB7,8,0,0;52EF805E~0~Scorpio Muzzle Brake|F41937A8,9,0,0;CB378A7C~0~Brighthour Micro;DD622ED1~0~Convert Micro;2FC5EE7B~0~Flexor Micro;3E8E8C0C~0~Stiff Tip Micro|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|AF03E3AF,25,1,0",
    ["A0F6D6A7"] = "F9C2DF2E:B4728725|D2D947AE,1,0,0;A73204B2~1~Standard;D8D1A801~0~Heavy|C771068F,3,0,0;007CC8A4~1~Standard Polymer;F1E22B6F~0~Oversized Polymer;F02B3285~0~Oversized Wood;B389BA23~0~Standard Wood|9649F2DF,5,0,0;2D2BE48E~1~Standard;8D410361~0~Night Glow|8A374CC4,7,0,0;FA32DEC2~1~8-Round;D65EEC71~0~15-Round|13588BF1,8,0,0;510E465F~0~Aftermath Suppressor;CBAAD926~0~Compensator;FAC599CF~0~Deever Tech Suppressor;BDE03D91~0~Muzzle Brake;80D5437C~0~Thread Cap|72B78039,9,0,0;37290385~0~Brighthour Micro;4802A538~0~Convert Micro;801F8162~0~Flexor Micro;B652EDC8~0~Stiff Tip Micro|D2F8CC54,32,0,0;2367DC88~1~Standard;9DD9D172~0~Modern;42259A07~0~Tactical|E4698365,27,0,0;6A89A4D9~1~Standard;BB6217A4~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|35D995B6,25,1,0",
    ["E33BF980"] = "6D6A06CF:D4CA8A71|6269CE3F,6,0,0;395FC448~0~Aftermath Tactical;1246F617~0~Brighthour Tactical|86540947,8,0,0;8FF7A1F3~0~Modified Choke;402D509C~0~Suppressor|1FD7EFE6,9,0,0;E234CFBD~0~Brighthour Holo;C68531B3~0~Brighthour Micro;EB51E1F7~0~Convert Holo;BBBB1C1F~0~Convert Micro;509A7F05~0~Flexor Micro;EE582BCD~0~Flexor Red Dot;6284A2E1~0~Stiff Tip Micro;C0C350A4~0~Stiff Tip Red Dot|D044D480,36,0,0;85BC28AC~0~Shell Holder|7BDAA6D8,10,0,0;74567EBF~1~Standard;A3C787A9~0~Removed|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|C5F6DA05,25,1,0",
    ["3A7F4DE1"] = "F21BD861:E05085EC|6CCF0699,38,0,0;FD7F40E7~1~Wood;E9322BD2~0~Polymer|F9B1712A,5,0,0;45D2DDA5~1~Standard;6CA6EF41~0~Night Glow|8A4B2EAB,8,0,0;A360CDC3~0~Modified Choke|FE733DBC,9,0,0;78E74079~0~Brighthour Holo;F65CA880~0~Brighthour Micro;532474F4~0~Convert Holo;E39A82FC~0~Convert Micro;067CCCDF~0~Flexor Micro;4E333AA1~0~Flexor Red Dot;F4CB297C~0~Stiff Tip Micro;20905EE8~0~Stiff Tip Red Dot|BC3A3488,10,0,0;69E99EBB~1~Wood;46DED10A~0~Polymer|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|63BA7673,25,1,0",
    ["F6A49C8C"] = "B0516924:D9140C1B|FE733DBC,9,0,0;78E74079~0~Brighthour Holo;F65CA880~0~Brighthour Micro;532474F4~0~Convert Holo;E39A82FC~0~Convert Micro;067CCCDF~0~Flexor Micro;4E333AA1~0~Flexor Red Dot;F4CB297C~0~Stiff Tip Micro;20905EE8~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|DB40103F,25,1,0",
    ["3DB03763"] = "E6700882:CF5303F3|17E5A82D,1,0,0;AEEEB143~1~24\" Standard;A49B9C9D~0~26\" Long|508DDB81,7,0,0;5DBF1DB8~1~5-Round Internal;A18BC3B1~0~5-Round External|A2738E95,8,0,0;CE1A61FF~0~Muzzle Brake;5CAB5062~0~Suppressor|B15A34AD,9,0,0;DFB3D1E8~1~Aftermath 3-9x Variable Zoom;022E369B~0~Convert 4-12x Variable Zoom|65C4047B,33,0,0;0CDF0A9F~1~Standard;F5EBD4A5~0~Modern|4760BDA4,10,0,0;F3419D2E~1~Standard Polymer;BFAF7CC4~0~Riser Polymer;12B69766~0~Riser Wood;01743993~0~Standard Wood|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|09FC7FD0,25,1,0",
    ["C4E9D4ED"] = "E865FAB8:11E019AA|17E5A82D,1,0,0;AEEEB143~1~24\" Standard;A49B9C9D~0~26\" Long|1C2A61E1,7,0,0;A18BC3B1~1~5-Round External;76E95185~0~10-Round External|A2738E95,8,0,0;CE1A61FF~0~Muzzle Brake;5CAB5062~0~Suppressor|B15A34AD,9,0,0;DFB3D1E8~0~Aftermath 3-9x Variable Zoom;022E369B~0~Convert 4-12x Variable Zoom|65C4047B,33,0,0;0CDF0A9F~1~Standard;F5EBD4A5~0~Modern|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|09FC7FD0,25,1,0",
    ["25EAE03C"] = "4542510E:FA12E791|1AE03E54,25,1,0",
    ["A17B7528"] = "C1FAF21E:555A36DD|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1",
    ["3DEF9F33"] = "E0FB0026:B56E40F5|6C9AA1B6,16,1,9|02474CD2,17,1,3|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1",
    ["7B806ACE"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["7834603F"] = "4542510E:FA12E791|1AE03E54,25,1,0",
    ["C35C9BF1"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["B371B958"] = "28C55020:5C7B1989|BD53ED9A,1,0,0;9B083A9C~1~11\" Standard;2CCAA71E~0~16.5\" Long;CBD9D028~0~7\" Short|0762CAE7,2,0,0;BFB9DCEE~0~Aftermath Tactical;E968304A~0~Alpha Defense Compact;246BA571~0~Treadbound Compact;DAAE91F8~0~Treadbound Tactical|FC830A40,3,0,0;E7BE1115~1~Standard;14956AC3~0~Straight|EFF157AB,4,0,0;CFCD58D8~1~Standard;B4F613BD~0~Long;59FFCFF5~0~Short|07EF6CF5,5,0,0;98AE8990~1~Standard;AA6E2D0F~0~Folding|4C3512CF,6,0,0;B1157C25~0~Aftermath Tactical;83D521A5~0~Brighthour Tactical|FF1A8F7C,7,0,0;57FB9924~1~30-Round Metal;F08BD2B2~0~20-Round Metal;0E1F0E30~0~20-Round Polymer;6A573DDB~0~30-Round Polymer;1A860E8D~0~40-Round Metal;24782271~0~40-Round Polymer|EB26E538,8,0,0;EA18E520~1~Flash Hider;6EB1A0DB~0~Aftermath Muzzle Brake;E6F7AF55~0~Aftermath Suppressor;64FE8D75~0~Deever Tech Muzzle Brake;D1B184C9~0~Deever Tech Suppressor;B78CB290~0~LAB Compensator;DC56C99C~0~Vom Feuer Muzzle Brake|F208C2F0,9,0,0;910AC650~0~Brighthour Holo;162DBE45~0~Brighthour Micro;A774730F~0~Convert Holo;205952A4~0~Convert Micro;C7D07A01~0~Flexor 2x Fixed Zoom;E421A649~0~Flexor 3x Fixed Zoom;EF669AE7~0~Flexor Micro;0B99700F~0~Flexor Red Dot;54A56563~0~Stiff Tip Micro;D4BD8258~0~Stiff Tip Ranger;F019B910~0~Stiff Tip Red Dot|F7E63D5E,10,0,0;4A0639B1~1~Standard;604F6643~0~Light|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|371BD6AD,25,1,0",
    ["9B877501"] = "A67D2C84:7CBC35A1|3BF0F8D3,2,0,0;DEC7852C~0~Aftermath Tactical;16C7752B~0~Alpha Defense Compact;6A8AF0CD~0~Treadbound Compact;F3A382F8~0~Treadbound Tactical|04F5E469,3,0,0;4E61A277~1~Standard;44EC8F8D~0~Tactical|94371C67,4,0,0;2457D75E~1~Standard;FF378D1E~0~Tactical|A13895F5,6,0,0;9C85ADA2~0~Aftermath Tactical;D28899AB~0~Brighthour Tactical|9ED73A92,7,0,0;FA3C2134~1~30-Round;AAAA9AF9~0~15-Round;F111BDC7~0~40-Round|B77890EE,8,0,0;E08CC7D5~0~Aftermath Suppressor;EE1562E6~0~Deever Tech Suppressor|FF43F038,9,0,0;6372841F~0~Brighthour Holo;E50A1916~0~Brighthour Micro;7579A82D~0~Convert Holo;F434376A~0~Convert Micro;E67F1983~0~Flexor Micro;5ED6296C~0~Flexor Red Dot;43ADD3E3~0~Stiff Tip Micro;7DCDE75B~0~Stiff Tip Red Dot|019D465D,10,0,0;B1907884~1~Standard;A093831E~0~Heavy;BB150CD0~0~Light|8E2A190E,27,0,0;899B9E02~1~Standard;1D930FCF~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|484B144B,25,1,0",
    ["EDDA1BF8"] = "B548F796:7D2C4648|351DA01B,2,0,0;DEC7852C~0~Aftermath Tactical;16C7752B~0~Alpha Defense Compact;6A8AF0CD~0~Treadbound Compact|04F5E469,3,0,0;4E61A277~1~Standard;44EC8F8D~0~Tactical|15336AB2,4,0,0;E8F5609A~1~Standard;DB9CC5E9~0~Tactical|A13895F5,6,0,0;9C85ADA2~0~Aftermath Tactical;D28899AB~0~Brighthour Tactical|9ED73A92,7,0,0;FA3C2134~1~30-Round;AAAA9AF9~0~15-Round;F111BDC7~0~40-Round|B77890EE,8,0,0;E08CC7D5~0~Aftermath Suppressor;EE1562E6~0~Deever Tech Suppressor|FF43F038,9,0,0;6372841F~0~Brighthour Holo;E50A1916~0~Brighthour Micro;7579A82D~0~Convert Holo;F434376A~0~Convert Micro;E67F1983~0~Flexor Micro;5ED6296C~0~Flexor Red Dot;43ADD3E3~0~Stiff Tip Micro;7DCDE75B~0~Stiff Tip Red Dot|8BC7F872,10,0,0;DEEA4961~1~Removed;A093831E~0~Heavy;BB150CD0~0~Light;B1907884~0~Standard|8E2A190E,27,0,0;899B9E02~1~Standard;1D930FCF~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|484B144B,25,1,0",
    ["48281305"] = "E6CE4F36:17B61137|930E6412,25,1,0",
    ["241C85A2"] = "FE5D2084:D01BFE8C|BDD96FBD,1,0,0;9B4BD939~1~6\" Standard;8DF9C969~0~9\" Long|6A73547B,3,0,0;12706346~1~Polymer;401EBFBE~0~Wood|0F1FD519,6,0,0;EC6A13AD~0~Aftermath Tactical;6278FFB9~0~Alpha Defense Compact;2DB2BC78~0~Brighthour Compact;1CC91AA5~0~Convert Compact|453E6ECD,7,0,0;136B939B~1~20-Round;E38DD338~0~36-Round;3D6BDF66~0~50-Round|0AB2AC21,8,0,0;ABE5BE21~0~Aftermath Suppressor;B6C0D3D7~0~Deever Tech Suppressor|6D9CD683,9,0,0;34961F54~0~Brighthour Micro;42B7BB97~0~Convert Micro;8A5871F3~0~Flexor Micro;C883EE49~0~Stiff Tip Micro|F3BE9DAB,10,0,0;1878BE48~1~Standard;4A642CF0~0~Removed;E699DA8B~0~Tactical|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|951E4269,25,1,0",
    ["77080F3E"] = "6AFFFCD6:7334BA7D|10E9A31D,1,0,0;70CB9AF5~1~18.5\" Standard;7D1A8FB8~0~13\" Short|16BCD734,38,0,0;E6285436~1~Wood;33C7A314~0~Polymer|3E282F21,6,0,0;7E2B4F59~0~Brighthour Compact;C3795A00~0~Convert Compact|72981EDB,7,0,0;8897B326~1~20-Round;5D33F29B~0~10-Round;4BF050AF~0~30-Round|25FAD758,8,0,0;D083DFC2~1~Wortham Flash Hider;DB8B2B23~0~Aftermath Muzzle Brake;E781E926~0~Aftermath Suppressor;A2FC40EA~0~Deever Tech Muzzle Brake;D9554CCD~0~Deever Tech Suppressor;F8E5E5D8~0~Duke Flash Hider;CA27885C~0~LAB Compensator|F5A8EB05,9,0,0;7AF81535~0~Aftermath 3-9x Variable Zoom;61D60133~0~Brighthour Holo;01E09218~0~Brighthour Micro;D143E0A1~0~Convert Holo;BBAD85B3~0~Convert Micro;6FB2A4F7~0~Flexor 2x Fixed Zoom;14838762~0~Flexor 3x Fixed Zoom;DDDB7786~0~Flexor Micro;D4CFC164~0~Flexor Red Dot;F84AAC64~0~Stiff Tip Micro;533BBE42~0~Stiff Tip Ranger;41671A99~0~Stiff Tip Red Dot|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|6A599A06,25,1,0",
    ["5694B416"] = "CC276EE2:CE281F65|373E2346,7,0,0;C012F70D~1~15-Round;51EA1AB9~0~25-Round|21E24A4D,8,0,0;2E809D09~0~Aftermath Suppressor;4038C079~0~Deever Tech Suppressor|8F05E50D,9,0,0;53345927~0~Aftermath 3-9x Variable Zoom;66D92116~0~Brighthour Holo;9E3C13CF~0~Brighthour Micro;192405A9~0~Convert Holo;23691E27~0~Convert Micro;15CE76F0~0~Flexor 2x Fixed Zoom;9DD88DB8~0~Flexor 3x Fixed Zoom;CD89636A~0~Flexor Micro;EA5FE62F~0~Flexor Red Dot;5C5400FD~0~Stiff Tip Micro;E3E8D941~0~Stiff Tip Ranger;789A02A1~0~Stiff Tip Red Dot|3D7CE30B,10,0,0;470B460A~1~Wood;A10C91EB~0~Polymer|62DF0D38,27,0,0;BFE5B607~1~Standard;B21C9A75~0~Competition|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|610AA3D6,25,1,0",
    ["40C2BFB8"] = "A87EA342:A286D3BA|D0A57453,1,0,0;58B67D62~1~2\" Standard;2AEE21D2~0~2\" Heavy|D243D714,3,0,0;B299B8B0~1~Standard Polymer;57AD4056~0~Oversized Polymer;C83C63F5~0~Oversized Wood;844EDC1B~0~Rubber;D9FC4296~0~Standard Wood|11FF9864,5,0,0;64A178F1~1~Standard;3817BC35~0~Aftermarket|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|6C9AA1B6,16,1,9|02474CD2,17,1,3|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|8CF182E6,24,1,13|6B88F101,25,1,0",
    ["817F229B"] = "9AABA63A:37997652|AEF16385,1,0,0;49162828~1~5\" Standard;F2580644~0~3\" Short;D2F842E1~0~7.5\" Long|5BCC2E89,2,0,0;C81450E7~0~Bespoke|838CABCE,7,0,0;489B0DE0~1~10-Round;5D73B76B~0~20-Round|3102CE2A,8,0,0;724FB99D~0~Aftermath Suppressor;9E421181~0~Deever Tech Suppressor|3D816315,9,0,0;C7EBD7F7~0~Brighthour Micro;D615744A~0~Convert Micro;E90AA12F~0~Flexor Micro;234495A2~0~Stiff Tip Micro|397D4A02,33,0,0;F88A2D13~1~Standard;E95F8EBE~0~Tactical|A0FA1D37,10,0,0;B06B0820~0~Light;409C5E6D~0~Tactical|06FF21B4,11,1,7|E52C5697,12,1,0|EE5C0DB9,13,1,8|79F7931E,14,1,10|197D1EB0,15,1,6|C312A58A,18,1,0;053CADCC~0~Coatrez Gloss;1D5511E3~0~Polymer Dye;1F587E2C~0~Coatrez Matte;5746BC56~0~Coatrez Metallic;CE4986D4~0~Coatrez Metallic|9D70DBEB,19,1,2|CF468D2A,28,1,0;2009227D~0~Coatrez Matte;8C4B46B0~0~Coatrez Metallic;91AEAF8F~0~Coatrez Gloss;9925CE6D~0~Polymer Dye;F462BB1C~0~Coatrez Metallic|8D89D952,29,1,1|CB1BAF9F,20,1,12|45302DEC,21,1,4|3DAD1679,22,1,11|AA5F82D3,23,1,5|1F432527,25,1,0",
}

-- Weapons with a known name: item = "category~name". Others are sorted by the game's own weapon group.
local NAMES = {
    ["63701876"] = "Pistols~Duke 1922",
    ["29EB8AE0"] = "Pistols~Fairview Kalinga .50",
    ["362C337E"] = "Pistols~Girardi ES9",
    ["B46F4EFE"] = "Pistols~Girardi ES18",
    ["5875B5DC"] = "Pistols~Klose K17",
    ["58A6DAA2"] = "Pistols~Klose K17 MCD",
    ["9FCAD864"] = "Pistols~Schlamm DRX",
    ["A0F6D6A7"] = "Pistols~Scorpio Nipper .38",
    ["63900E61"] = "Revolvers~Duke Mustang .357",
    ["B0942FB7"] = "Revolvers~Hawk & Little .38",
    ["796A1F2A"] = "Revolvers~Hawk & Little Morgan",
    ["A96D4140"] = "Revolvers~Scorpio Akulus",
    ["40C2BFB8"] = "Revolvers~Wortham WCR1",
    ["78F78BAD"] = "SMGs~AdB PD-90",
    ["5EA6E528"] = "SMGs~BZI Vatra",
    ["3B209582"] = "SMGs~Deever Tech DSG",
    ["42A2194A"] = "SMGs~Schlamm DW-9",
    ["9B877501"] = "SMGs~Vom Feuer VF5",
    ["EDDA1BF8"] = "SMGs~Vom Feuer VF5C",
    ["241C85A2"] = "SMGs~Wortham W-10",
    ["817F229B"] = "SMGs~Zhang Wu Type 9",
    ["D20C3144"] = "Assault Rifles~AdB FRA",
    ["298D4E30"] = "Assault Rifles~Duke 556",
    ["1CDD313E"] = "Assault Rifles~Hillinger Heathen",
    ["01B42DD9"] = "Assault Rifles~Kozlov Hind",
    ["5DD5E66D"] = "Assault Rifles~Kozlov KZ-59",
    ["B371B958"] = "Assault Rifles~Vom Feuer VF-G1",
    ["E685E32F"] = "Rifles~Hawk & Little Mediator",
    ["ACBF3E81"] = "Rifles~Hillinger M306",
    ["CF339C0D"] = "Rifles~Hillinger M306 TMR",
    ["77080F3E"] = "Rifles~Wortham W-14",
    ["5694B416"] = "Rifles~Wortham W-22",
    ["73C0E6BD"] = "Shotguns~Fortune & Son Gorse 425",
    ["F238661C"] = "Shotguns~Fortune & Son Moreland 850",
    ["2E40179C"] = "Shotguns~Girardi AZ1200",
    ["A4C51AAE"] = "Shotguns~Girardi Super400",
    ["218CBD7D"] = "Shotguns~Girardi Verro",
    ["8A47693C"] = "Shotguns~Goodwin Comshot 12",
    ["62315124"] = "Shotguns~Kozlov KVGA-12",
    ["6EE185AC"] = "Shotguns~Mason & Keen Longshot",
    ["DD26FA33"] = "Shotguns~Mason & Keen Shortstraw",
    ["3A7F4DE1"] = "Shotguns~Shrewsbury Drifter",
    ["F6A49C8C"] = "Shotguns~Shrewsbury Hobo",
    ["F6F083A9"] = "Sniper Rifles~Fairview FF-50",
    ["2F824957"] = "Sniper Rifles~Fairview FF-SR",
    ["13A8DC79"] = "Sniper Rifles~Fortune & Son Laird 350",
    ["3DB03763"] = "Sniper Rifles~Shrewsbury SM-69",
    ["C4E9D4ED"] = "Sniper Rifles~Shrewsbury SMS-01",
    ["D1882243"] = "Machine Guns~AdB M350",
    ["F2FB85F4"] = "Machine Guns~Goodwin LMG 6",
    ["7115D13A"] = "Launchers~Deever Tech GLR40",
    ["1FEF3CBD"] = "Launchers~Hauners H-AT",
    ["9A605B86"] = "Launchers~Hillinger Boomer",
    ["9C7767FE"] = "Special Guns~Arras Bullhead",
    ["CECD88AB"] = "Special Guns~Arras Flasher",
    ["F591E1D5"] = "Special Guns~Coil Shocker",
    ["82ACE2D4"] = "Throwables~Flash Grenade",
    ["C24E18BF"] = "Throwables~Frag Grenade",
    ["517AB3F0"] = "Throwables~Molotov",
    ["25EAE03C"] = "Throwables~Sticky Bomb",
    ["8D6185FC"] = "Melee~Bushcraft Knife",
    ["98E79C22"] = "Melee~Chef's Knife",
    ["D5B28DE0"] = "Melee~Cleaver",
    ["4969611C"] = "Melee~Combat Knife",
    ["EC26DA4A"] = "Melee~Diving Knife",
    ["BB98E9A9"] = "Melee~EDC Knife",
    ["1F1A340C"] = "Melee~Fillet Knife",
    ["6B992EEE"] = "Melee~Hunting Knife",
    ["ED6E6008"] = "Melee~Machete",
    ["A17B7528"] = "Melee~Survival Knife",
    ["3DEF9F33"] = "Melee~Switchblade",
    ["8A545EC9"] = "Melee~Vegetable Knife",
    ["A856495A"] = "Melee~Aluminum Bat",
    ["29E48687"] = "Melee~Baseball Bat",
    ["304358ED"] = "Melee~Baton",
    ["E9578D10"] = "Melee~Brass Knuckles",
    ["3BB4EDF6"] = "Melee~Claw Hammer",
    ["573FE73A"] = "Melee~Claw Hammer #2",
    ["F59F9D17"] = "Melee~Claw Hammer #3",
    ["92B24A47"] = "Melee~Club Hammer",
    ["D39BACD9"] = "Melee~Crowbar",
    ["72E7B75C"] = "Melee~Mallet",
    ["2EDAFB4B"] = "Melee~Pipe",
    ["2ADA4BA0"] = "Melee~Pipe Wrench",
    ["DC972F17"] = "Melee~Pipe Wrench #2",
    ["25DCBACC"] = "Melee~Pool Cue",
    ["FB1F3128"] = "Melee~Shovel",
    ["57DF654F"] = "Melee~Shovel #2",
    ["CD41EFD4"] = "Melee~Shovel #3",
    ["027DF103"] = "Melee~Sledgehammer",
    ["44B3E022"] = "Melee~Spade",
    ["C64CC482"] = "Melee~Torque Wrench",
    ["535741A4"] = "Melee~Wrench",
    ["6531E559"] = "Melee~Wrench #2",
    ["665A20B5"] = "Sports & Toys~Basketball",
    ["B77A8708"] = "Sports & Toys~Easter Egg",
    ["300AEA9F"] = "Sports & Toys~Football",
    ["0208AC5F"] = "Sports & Toys~Golf Club (Driver)",
    ["2B14D923"] = "Sports & Toys~Golf Club (Iron)",
    ["74FBF8D2"] = "Sports & Toys~Golf Club (Mini Putter)",
    ["1D1EABBB"] = "Sports & Toys~Golf Club (Putter)",
    ["6D3C24F6"] = "Sports & Toys~Golf Club (Wedge)",
    ["9BFBEA47"] = "Sports & Toys~Mini Football",
    ["7B806ACE"] = "Sports & Toys~Tennis Racket",
    ["C35C9BF1"] = "Sports & Toys~Volleyball",
    ["48281305"] = "Sports & Toys~Wheee Disc",
    ["9B1C613C"] = "-~Binoculars",
    ["A120AF7B"] = "-~Binoculars #2",
    ["A6023444"] = "-~Camera",
    ["CCCA787D"] = "-~Fishing Rod",
    ["EBA4BBDE"] = "-~Flashlight",
    ["A2FB1CAE"] = "-~Gas Can",
    ["D17E2826"] = "-~Metal Detector",
    ["A13BCF8E"] = "-~Assault Rifle (Story Version)",
    ["5DDF8E20"] = "-~Hauners H-AT (Story Version)",
    ["7F0243FE"] = "-~Pistol (Story Version)",
    ["E33BF980"] = "-~Shotgun (Story Version)",
    ["117C38E9"] = "-~Unarmed Variant 1",
    ["36570765"] = "-~Unarmed Variant 2",
    ["49D27B05"] = "-~Unarmed Variant 3",
    ["51F46B13"] = "-~Unarmed Variant 4",
    ["7CE5574E"] = "-~Unarmed Variant 5",
    ["AA9A07A0"] = "-~Unarmed Variant 6",
    ["CA18897A"] = "-~Unarmed Variant 7",
    ["D09C7B82"] = "-~Unarmed Variant 8",
    ["E55C5763"] = "-~Unarmed Variant 9",
    ["E7A06CE9"] = "-~Unarmed Variant 10",
    ["ED1CDFF9"] = "-~Unarmed Variant 11",
    ["F0C8AEDA"] = "-~Unarmed Variant 12",
    ["7834603F"] = "-~Unnamed Throwable",
}


-- What each colour and finish looks like, measured on a real gun in the running game.
Data.COLORS = {
    ["Aluminum"] = { 233, 233, 233 },
    ["Antique"] = { 227, 197, 108 },
    ["Battleship"] = { 161, 150, 136 },
    ["Brick"] = { 188, 77, 71 },
    ["Cobalt"] = { 106, 138, 195 },
    ["Coyote"] = { 178, 144, 88 },
    ["Dark Bronze"] = { 147, 114, 75 },
    ["Dirt"] = { 159, 133, 94 },
    ["Dune"] = { 197, 174, 144 },
    ["Engine"] = { 111, 101, 89 },
    ["Foliage"] = { 131, 136, 97 },
    ["Galaxy"] = { 91, 94, 118 },
    ["Glacier"] = { 199, 220, 220 },
    ["Gull"] = { 197, 185, 170 },
    ["Iron"] = { 176, 160, 143 },
    ["Lake"] = { 146, 163, 172 },
    ["Light Bronze"] = { 168, 143, 92 },
    ["Military"] = { 103, 93, 70 },
    ["Panther"] = { 79, 70, 61 },
    ["Plum"] = { 116, 81, 99 },
    ["Ranger"] = { 115, 110, 87 },
    ["Raspberry"] = { 216, 129, 141 },
    ["Red Fox"] = { 232, 147, 73 },
    ["Sapphire"] = { 85, 86, 89 },
    ["Shark"] = { 128, 117, 110 },
    ["Sierra"] = { 190, 159, 112 },
    ["Stealth"] = { 93, 81, 71 },
    ["Sunset"] = { 235, 126, 65 },
    ["Teal"] = { 121, 163, 151 },
    ["Titanium"] = { 222, 218, 215 },
    ["Tungsten"] = { 209, 199, 179 },
    ["Wasabi"] = { 185, 199, 81 },
    ["Woodland"] = { 103, 100, 72 },
}

Data.FINISHES = {
    ["Black Oxide Treatment (Matte)"] = { 101, 95, 69 },
    ["Bluing Treatment (Polished)"] = { 53, 54, 79 },
    ["Brass Plating (Matte)"] = { 227, 218, 158 },
    ["Brass Plating (Polished)"] = { 158, 145, 104 },
    ["Brass Plating (Satin)"] = { 192, 185, 125 },
    ["Bronze Plating (Matte)"] = { 226, 209, 162 },
    ["Bronze Plating (Polished)"] = { 154, 132, 108 },
    ["Bronze Plating (Satin)"] = { 189, 169, 129 },
    ["Browning Treatment (Matte)"] = { 103, 83, 67 },
    ["Chrome Plating (Polished)"] = { 156, 160, 193 },
    ["Coatrez Gloss"] = { 102, 113, 90 },
    ["Coatrez Matte"] = { 112, 104, 102 },
    ["Coatrez Metallic"] = { 202, 195, 190 },
    ["Copper Plating (Matte)"] = { 233, 209, 180 },
    ["Copper Plating (Polished)"] = { 165, 131, 126 },
    ["Copper Plating (Satin)"] = { 198, 169, 148 },
    ["Dark (Oiled)"] = { 92, 58, 36 },
    ["Dark (Varnished)"] = { 92, 58, 36 },
    ["Extra Dark (Oiled)"] = { 58, 38, 26 },
    ["Extra Dark (Varnished)"] = { 58, 38, 26 },
    ["Glydon Coating (Gloss)"] = { 181, 171, 158 },
    ["Glydon Coating (Matte)"] = { 212, 204, 186 },
    ["Gold Plating (Matte)"] = { 236, 213, 121 },
    ["Gold Plating (Polished)"] = { 169, 137, 71 },
    ["Gold Plating (Satin)"] = { 201, 176, 87 },
    ["Hard Anodized Coating (Matte)"] = { 118, 103, 99 },
    ["Iridescent Coating (Satin)"] = { 68, 106, 72 },
    ["Light (Oiled)"] = { 188, 138, 88 },
    ["Light (Varnished)"] = { 188, 138, 88 },
    ["Natural (Oiled)"] = { 150, 98, 58 },
    ["Natural (Varnished)"] = { 150, 98, 58 },
    ["Nickel Boron Coating (Polished)"] = { 155, 145, 142 },
    ["Oxalate Treatment (Matte)"] = { 83, 70, 64 },
    ["Polymer Dye"] = { 96, 96, 92 },
    ["Red (Oiled)"] = { 142, 50, 34 },
    ["Red (Varnished)"] = { 142, 50, 34 },
    ["Stainless Steel (Matte)"] = { 218, 214, 213 },
    ["Stainless Steel (Polished)"] = { 138, 135, 158 },
    ["Stainless Steel (Satin)"] = { 173, 172, 176 },
    ["Teclak Coating (Matte)"] = { 94, 79, 71 },
    ["Titanium Nitride Coating (Polished)"] = { 141, 109, 22 },
}

-- The parts of a gun that take a finish and a colour of their own: { finish slot, colour slot, name }.
-- Seen in the game: which slot paints what was checked on several guns.
local REGIONS = {
    { 0x6C9AA1B6, 0x02474CD2, "Body" },
    { 0xCB1BAF9F, 0x45302DEC, "Main Metal" },
    { 0x79F7931E, 0x197D1EB0, "Bolt and Chamber" },
    { 0x3DAD1679, 0xAA5F82D3, "Small Parts" },
    { 0xCF468D2A, 0x8D89D952, "Frame and Grip" },
    { 0xC312A58A, 0x9D70DBEB, "Stock and Grips" },
    { 0x8CF182E6, 0, "Wood" },
}
Data.WRAP = 0x06FF21B4
-- Sorted by their names. A wrap that is in no group goes under "Other".
Data.WRAP_GROUPS = {
    { "Forest Camo", "Autumn Stencil Camo|Black Woodland Camo|Classic Jungle Camo|Coniferous Forest|Duck Hunter Camo|Fallout Forest Camo|Huntsman|Jungle Camo|Leaf Stencil|Marsh Hunter|Midwestern Forest|Seaweed Camo|Summer Stencil Camo|Summer Woodland Camo|Swamp Camo|Wildwood|Woodland Camo" },
    { "Desert Camo", "Badlands|Desert Camo|Digital Desert Camo|Dune Camo|Safari Camo|Sandy Storm" },
    { "Urban & Night Camo", "Blue Hexagon Camo|Classic Urban Camo|Deepwater Camo|Dusk Camo|Midnight Camo|Midnight City Camo|Mono Dusk Camo|Mono Flecktarn|Mono Tiger Stripe Camo|Night Camo|Orange Urban Camo|Two-Tone Urban Camo|Underground Camo|Urban Camo" },
    { "Other Camo", "Fashion Camo|Geometric Camo|Gritty Camo|Multitarn Camo|Muted Fashion Camo|Pink Camo|Pink Classic Camo|Ragged Camo|Splinter Camo|Star Camo|Stencil Camo" },
    { "Animals", "Bottom Feeder|Cobweb|Cottonmouth|Dead Candy Fish|Disco Cat|Dragon Skin|Electric Cheetah|Giraffe Print|Jaguar|Leonida Watersnake|Manatees|ORCA|Ratface|Raven|Sea Krait|Serpent|Urban Zebra" },
    { "Patterns", "Black Dazzle|Caution Tape|Chalk Stripes|Dazzle Me|Earned Stripes|Gold Topo Map|Hexagons|Kaleidoscope|Maze|Pink Topo Map|Restless|Rugged Geometry|Sharp Lines|Spot On" },
    { "Tropical & Nature", "Into The Wild|Jungle Fever|Jungle Party|Oasis|Spring is Coming|Tropical|Veg Patch|Vice City Sunset|Vintage Floral" },
    { "Patriotic", "American Angels|American Frontier|Born to be Free|Defenders|Elite Force|Motherland|Prestige|Protecting Your Rights|We The People" },
    { "Dark & Dangerous", "Bang Bang|Battle Storm|Behind Bars|Blood Marks|Blood Moon|Bullet Proof|Infected|Narcos|Santo Capra|Triggered|We Bite Back|Zero Day" },
    { "Street & Neon", "Abstract Paint Job|Back to Basics|Game Room|Golden Shower|Neon Burst|Neon Pop|Off-Road|Sessanta Nove|Sticky|Tagged|The OG|Thrillbilly|To Space and Beyond|Urban Legend|Wet Dream|Zaza" },
    { "Transparent", "Transparent Camo|Transparent Hacked|Transparent Mischief|Transparent Tropical" },
}
Data.COVERAGE = 0xE52C5697
local HIDDEN = { [0xEE5C0DB9] = true } -- 54 wrap options that change nothing on the gun

local function palette(index)
    local options, used = {}, {}
    for hash, name in string.gmatch(PALETTES[index] or "", "(%x+)~([^;]*)") do
        used[name] = (used[name] or 0) + 1
        options[#options + 1] = { item = tonumber(hash, 16), name = used[name] > 1 and name .. " " .. used[name] or name,
            plain = name }
    end
    return options
end

-- category, name. The category is "-" for things that are not loadout weapons (camera, binoculars ...).
function Data.name(weapon)
    local text = NAMES[string.format("%08X", weapon)]
    if text == nil then
        return nil
    end
    return string.match(text, "^([^~]*)~(.*)$")
end

function Data.known()
    local out = {}
    for hash in pairs(NAMES) do
        out[#out + 1] = tonumber(hash, 16)
    end
    return out
end

function Data.has(weapon)
    return WEAPONS[string.format("%08X", weapon)] ~= nil
end

-- { base_slot, base_part, slots = { { slot, kind, finish, options = { { item, name, default } } } } }
-- or nil for a weapon that takes no parts.
function Data.weapon(weapon)
    local text = WEAPONS[string.format("%08X", weapon)]
    if text == nil then
        return nil
    end
    local out = { slots = {} }
    for section in string.gmatch(text, "[^|]+") do
        if out.base_slot == nil then
            local slot, part = string.match(section, "^(%x+):(%x+)$")
            out.base_slot, out.base_part = tonumber(slot, 16), tonumber(part, 16)
        else
            local slot, kind, finish, pal, rest = string.match(section, "^(%x+),(%d+),(%d+),(%d+)(.*)$")
            local options = {}
            for hash, default, name in string.gmatch(rest, ";(%x+)~(%d)~([^;]*)") do
                options[#options + 1] = { item = tonumber(hash, 16), name = name, default = default == "1" }
            end
            if tonumber(pal) > 0 then
                for _, option in ipairs(palette(tonumber(pal))) do
                    options[#options + 1] = option
                end
            end
            out.slots[#out.slots + 1] = {
                slot = tonumber(slot, 16),
                kind = Data.KINDS[tonumber(kind)] or "Part",
                finish = finish == "1",
                options = options,
            }
        end
    end
    -- The three groups the menu shows.
    local by_slot, attachments, regions = {}, {}, {}
    for _, slot in ipairs(out.slots) do
        by_slot[slot.slot] = slot
        if not slot.finish and #slot.options > 1 then
            attachments[#attachments + 1] = slot
        end
    end
    for _, region in ipairs(REGIONS) do
        local finish, color = by_slot[region[1]], by_slot[region[2]]
        if finish ~= nil and #finish.options > 0 then
            local name = region[3]
            if region[1] == 0xCB1BAF9F and by_slot[0x6C9AA1B6] ~= nil then
                name = "Magazine and Extras"
            elseif region[1] == 0xC312A58A and by_slot[0xCF468D2A] ~= nil then
                name = "Other Polymer"
            end
            if color ~= nil and #color.options == 0 then
                color = nil
            end
            regions[#regions + 1] = { name = name, finish = finish, color = color }
        end
    end
    out.by_slot, out.attachments, out.regions = by_slot, attachments, regions
    out.wrap, out.coverage = by_slot[Data.WRAP], by_slot[Data.COVERAGE]
    if out.wrap ~= nil and #out.wrap.options == 0 then
        out.wrap = nil
    end
    if out.coverage ~= nil then
        out.coverage.options = {
            { item = 0x290D3A59, name = "Whole Gun" },
            { item = 0xA994BB62, name = "Attachments Only" },
        }
    end
    for i = #out.slots, 1, -1 do
        if HIDDEN[out.slots[i].slot] or #out.slots[i].options == 0 then
            table.remove(out.slots, i)
        end
    end
    return out
end

return Data
