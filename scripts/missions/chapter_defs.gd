class_name ChapterDefs
extends RefCounted
## All story content, mission steps and spawn tables. Anchors are resolved by the
## level builder, so content and geometry stay decoupled.

const CHAPTERS := [
	{
		"id": 0, "level": "mahal", "spawn": "haveli_gate",
		"title": "The Haveli Gate", "title_hi": "हवेली का द्वार",
		"subtitle": "Chapter I", "time": 0.80, "weather": "none", "music": "explore",
		"objective": "Enter the haveli and light the lamps in the aangan.",
		"intro": [
			["NARRATOR", "हवेली का बाहरी द्वार खुला था। अंदर से हवा नहीं, साँसें आ रही थीं।", "The outer gate of the haveli stood open. What came from inside was not wind, but breathing."],
			["ARJUN", "देवराजपुर की हवेली... माँ ने इसका नाम भी नहीं लेने दिया था।", "The haveli of Devrajpur... my mother would not even let me speak its name."],
			["MEERA", "तुम देर से आए, अर्जुन। दीये जलाओ — वरना रात तुम्हें भी ले जाएगी।", "You are late, Arjun. Light the lamps — or the night will take you too."],
			["ARJUN", "तुम कौन हो? हवेली में कोई क्यों नहीं है?", "Who are you? Why is no one in this haveli?"],
			["MEERA", "जो यहाँ रुका, वह अब यहाँ नहीं है। आँगन तक आओ, और दीये जलाओ।", "Those who stayed are no longer here. Come to the courtyard, and light the lamps."],
		],
		"outro": [
			["BABA RUDRANATH", "तुमने दीये जलाए। अब हवेली जानती है कि तुम आए हो।", "You lit the lamps. Now the haveli knows you have come."],
			["ARJUN", "कौन जानती है? क्या यह सब सच है?", "Who knows? Is any of this real?"],
			["BABA RUDRANATH", "दीवान-ए-ख़ास में तुम्हें उत्तर मिलेगा। वहाँ जाओ, और आईने में मत देखना।", "You will find answers in the grand hall. Go there — and do not look into the mirrors."],
		],
		"steps": [
			{"id": "meet", "type": "talk", "target": "meera", "text": "Find Meera by the aangan well", "text_hi": "आँगन के कुएँ पर मीरा को खोजो"},
			{"id": "lamps", "type": "collect", "item": "oil_lamp", "count": 3, "text": "Gather three oil lamps for the shrine", "text_hi": "मंदिर के लिए तीन दीये इकट्ठे करो"},
			{"id": "light", "type": "interact", "target": "shrine", "text": "Light the aangan shrine", "text_hi": "आँगन के मंदिर में दीये जलाओ",
				"on_complete": [{"action": "spawn", "enemy": "shadow", "at": ["path_north", "lamp3"], "count": 2},
					{"action": "subtitle", "speaker": "MEERA", "hi": "दीये जल गए... अब भागो!", "en": "The lamps are lit... now run!"}]},
			{"id": "escape", "type": "reach", "target": "gate", "text": "Return to the haveli gate", "text_hi": "हवेली के द्वार पर लौटो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["oil_lamp", "lamp1"], ["oil_lamp", "lamp2"], ["oil_lamp", "lamp3"], ["matchbox", "meera"], ["bandage", "well"]],
		"npcs": [["meera", "meera"]],
		"enemies": [],
		"collectible": ["locket", "well_shadow"],
		"hint": "Follow the diyas along the aangan. Meera waits by the well.",
	},
	{
		"id": 1, "level": "mahal", "spawn": "path_south",
		"title": "The Haveli of Whispers", "title_hi": "फुसफुसाती हवेली",
		"subtitle": "Chapter II", "time": 0.95, "weather": "none", "music": "haunt",
		"objective": "Recover the family's diary and open the sealed hall door.",
		"intro": [
			["NARRATOR", "हवेली के भीतर हर दरवाज़ा अपने आप खुलता है। हर आईना किसी और को दिखाता है।", "Inside the haveli every door opens by itself. Every mirror shows someone else."],
			["ARJUN", "यह खून है... और यह ताज़ा है।", "This is blood... and it is fresh."],
			["CHUDAIL", "आओ... बहुत दिनों बाद कोई मेहमान आया है।", "Come... after so many days, a guest."],
		],
		"outro": [
			["MEERA", "तुमने उसका नाम पढ़ लिया। अब वह तुम्हारा पीछा करेगी।", "You read her name. Now she will follow you."],
			["ARJUN", "उसकी कहानी अधूरी है। पन्ने चारों ओर बिखरे हैं।", "Her story is unfinished. The pages are scattered everywhere."],
			["MEERA", "मंदिर जाओ। त्रिशूल वहीं है।", "Go to the temple. The trishul is there."],
		],
		"steps": [
			{"id": "pages", "type": "collect", "item": "diary_page", "count": 3, "text": "Recover the three diary pages", "text_hi": "डायरी के तीन पन्ने खोजो"},
			{"id": "well", "type": "reach", "target": "courtyard", "text": "Search the aangan well", "text_hi": "आँगन के कुएँ को देखो"},
			{"id": "seal", "type": "puzzle", "puzzle": "haveli_seal", "text": "Open the sealed door in the grand hall", "text_hi": "मुख्य कक्ष का सीलबंद दरवाज़ा खोलो",
				"on_complete": [{"action": "spawn", "enemy": "chudail", "at": ["hall"], "count": 1},
					{"action": "subtitle", "speaker": "CHUDAIL", "hi": "तुमने मेरा नाम जगा दिया, अर्जुन।", "en": "You have woken my name, Arjun."}]},
			{"id": "escape", "type": "reach", "target": "exit", "text": "Escape through the haveli gate", "text_hi": "हवेली के द्वार से भागो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["diary_page", "page1"], ["diary_page", "page2"], ["diary_page", "page3"], ["battery", "page2"], ["bandage", "stair"]],
		"npcs": [],
		"enemies": [["shadow", "hall_corner"]],
		"collectible": ["royal_seal", "mirror_room"],
		"hint": "The pages burn near the lamps but survive in the dark. The library and mirror room keep them.",
	},
	{
		"id": 2, "level": "mahal", "spawn": "item1",
		"title": "The Temple of Kali", "title_hi": "काली का मंदिर",
		"subtitle": "Chapter III", "time": 0.35, "weather": "none", "music": "mystic",
		"objective": "Wake the temple guardians and claim the trishul.",
		"intro": [
			["BABA RUDRANATH", "यह मंदिर हवेली की नींव में बना है। तीन सौ साल से इसका द्वार बंद है।", "This temple was built into the haveli's foundation. Its door has been sealed for three hundred years."],
			["ARJUN", "मेरे पास कोई और रास्ता नहीं है।", "I have no other road."],
			["BABA RUDRANATH", "तीन भेंट चढ़ाओ। तीन मूर्तियाँ घुमाओ। फिर जो जागे, उससे लड़ो।", "Make three offerings. Turn three idols. Then fight what wakes."],
		],
		"outro": [
			["ARJUN", "त्रिशूल जाग रहा है... यह ठंडा नहीं है।", "The trishul is waking... it is not cold."],
			["BABA RUDRANATH", "अब तुम्हारे पास हथियार है। पर याद रखना — हर प्रहार एक कर्ज़ है।", "Now you have a weapon. But remember — every strike is a debt."],
		],
		"steps": [
			{"id": "offerings", "type": "collect", "item": "offering", "count": 3, "text": "Find the three offerings", "text_hi": "तीन भेंट खोजो"},
			{"id": "altar", "type": "interact", "target": "altar", "text": "Place the offerings before the Devi", "text_hi": "देवी के सामने भेंट चढ़ाओ"},
			{"id": "idols", "type": "puzzle", "puzzle": "temple_idols", "text": "Turn the idols to face the flame", "text_hi": "मूर्तियों को अग्नि की ओर घुमाओ",
				"on_complete": [{"action": "spawn", "enemy": "temple_guardian", "at": ["guard1", "guard2"], "count": 2},
					{"action": "subtitle", "speaker": "BABA RUDRANATH", "hi": "पत्थर जाग गए। अब लड़ो!", "en": "The stone has woken. Now fight!"}]},
			{"id": "trishul", "type": "interact", "target": "trishul", "text": "Take the trishul from the plinth", "text_hi": "वेदी से त्रिशूल उठाओ",
				"on_complete": [{"action": "give_weapon", "weapon": "trishul"}, {"action": "chapter_end"}]},
		],
		"pickups": [["offering", "item1"], ["offering", "item2"], ["offering", "item3"], ["battery", "crypt"], ["bandage", "courtyard"]],
		"npcs": [],
		"enemies": [],
		"collectible": ["kali_eye", "crypt"],
		"hint": "The guardians sleep standing. Do not step on the black stone.",
	},
	{
		"id": 3, "level": "mahal", "spawn": "forest_center",
		"title": "The Glass Forest", "title_hi": "काँच का वन",
		"subtitle": "Chapter IV", "time": 0.72, "weather": "none", "music": "explore",
		"objective": "Cross the overgrown conservatory and find Baba's camp.",
		"intro": [
			["NARRATOR", "हवेली के पीछे काँच का वन है — एक शीशे का शीतकक्ष जिसे किसी ने जंगल बना दिया।", "Behind the haveli lies the glass forest — a conservatory someone turned into a jungle."],
			["ARJUN", "बाबा ने कहा था — पेड़ों को नाम से मत पुकारना।", "Baba said — do not call the trees by name."],
			["FOREST SPIRIT", "अर्जुन... अर्जुन... तुम्हारी माँ ने तुम्हें बचाया था। हमें क्यों छोड़ा?", "Arjun... Arjun... your mother saved you. Why did you leave us?"],
		],
		"outro": [
			["BABA RUDRANATH", "तुम काँच के वन से ज़िंदा निकले। यह अच्छा है।", "You came out of the glass forest alive. That is good."],
			["ARJUN", "पत्तों में मेरी माँ की आवाज़ थी।", "My mother's voice was in the leaves."],
			["BABA RUDRANATH", "तुम्हारी माँ ने ही रक्त चुड़ैल को जन्म दिया। यह कहानी अभी खत्म नहीं हुई।", "Your mother gave birth to the Rakt Chudail. This story is not over."],
		],
		"steps": [
			{"id": "baba", "type": "talk", "target": "baba", "text": "Find Baba Rudranath's camp among the plants", "text_hi": "पौधों के बीच बाबा रुद्रनाथ का डेरा खोजो"},
			{"id": "herbs", "type": "collect", "item": "herb", "count": 5, "text": "Gather five kalmegh herbs", "text_hi": "पाँच कालमेघ जड़ी-बूटियाँ इकट्ठी करो",
				"on_complete": [{"action": "spawn", "enemy": "pishach", "at": ["forest_center", "tree_line"], "count": 2},
					{"action": "music", "track": "chase"}]},
			{"id": "survive", "type": "survive", "seconds": 40.0, "text": "Survive the pishach hunt", "text_hi": "पिशाचों का शिकार झेलो"},
			{"id": "clearing", "type": "reach", "target": "camp", "text": "Reach Baba's camp", "text_hi": "बाबा के डेरे तक पहुँचो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["herb", "herb1"], ["herb", "herb2"], ["herb", "herb3"], ["herb", "herb4"], ["herb", "herb5"], ["battery", "camp"], ["bandage", "shrine_small"]],
		"npcs": [["baba", "baba"]],
		"enemies": [["forest_spirit", "tree1"], ["forest_spirit", "tree2"], ["forest_spirit", "tree3"]],
		"collectible": ["bone_flute", "lake"],
		"hint": "Crouch when the leaves go silent.",
	},
	{
		"id": 4, "level": "mahal", "spawn": "pyre_back",
		"title": "The Cremation Chamber", "title_hi": "श्मशान कक्ष",
		"subtitle": "Chapter V", "time": 1.02, "weather": "none", "music": "haunt",
		"objective": "Burn the Pishach Alpha's mortal remains.",
		"intro": [
			["INSPECTOR VIKRAM", "आठ लोग लापता। सबके शरीर मिले, सबके चेहरे नहीं।", "Eight people missing. All the bodies found. None of the faces."],
			["ARJUN", "तुम पुलिस हो? हवेली में क्या कर रहे हो?", "You are police? What are you doing in this haveli?"],
			["INSPECTOR VIKRAM", "मैं उस चीज़ का पीछा कर रहा हूँ जिसने मेरी बेटी को लिया। तुम्हारी मदद चाहिए।", "I am hunting the thing that took my daughter. I need your help."],
		],
		"outro": [
			["INSPECTOR VIKRAM", "वह जल गया... पर उसकी छाया भाग गई।", "It burned... but its shadow escaped."],
			["ARJUN", "पाठशाला के नीचे सुरंगें हैं। वहाँ कुछ छिपा है।", "There are tunnels under the schoolroom. Something is hidden there."],
			["INSPECTOR VIKRAM", "मेरी बेटी वहीं आखिरी बार देखी गई थी।", "My daughter was last seen there."],
		],
		"steps": [
			{"id": "bones", "type": "collect", "item": "bone", "count": 3, "text": "Gather the alpha's three bones", "text_hi": "अल्फा की तीन हड्डियाँ इकट्ठी करो"},
			{"id": "pyre", "type": "interact", "target": "pyre", "count": 3, "text": "Build the funeral pyre", "text_hi": "चिता बनाओ"},
			{"id": "light", "type": "interact", "target": "pyre_fire", "text": "Light the pyre", "text_hi": "चिता जलाओ",
				"on_complete": [{"action": "spawn", "enemy": "pishach_alpha", "at": ["pyre"], "count": 1},
					{"action": "music", "track": "boss"}]},
			{"id": "boss", "type": "kill", "tag": "boss", "count": 1, "text": "Destroy the Pishach Alpha", "text_hi": "पिशाच अल्फा को नष्ट करो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["bone", "bone1"], ["bone", "bone2"], ["bone", "bone3"], ["battery", "ghat_edge"], ["bandage", "temple_small"]],
		"npcs": [["vikram", "vikram"]],
		"enemies": [["pishach", "ghat1"], ["pishach", "ghat2"]],
		"collectible": ["vikram_badge", "pyre_back"],
		"hint": "Pishach fear fire. Stay in the light of the pyres.",
	},
	{
		"id": 5, "level": "mahal", "spawn": "class7",
		"title": "The Haunted Schoolroom", "title_hi": "भूतिया पाठशाला",
		"subtitle": "Chapter VI", "time": 1.06, "weather": "none", "music": "haunt",
		"objective": "Find Vikram's evidence and open the stairwell to the undercroft.",
		"intro": [
			["NARRATOR", "पाठशाला की घंटी रात 3 बजे बजती है। बच्चों की हँसी अभी भी कक्षा सात में है।", "The schoolroom bell rings at 3 a.m. The children's laughter is still in class seven."],
			["INSPECTOR VIKRAM", "मेरी बेटी की कॉपी यहाँ है। उसने लिखा था — 'वह कुएँ में रहती है'।", "My daughter's notebook is here. She wrote — 'she lives in the well'."],
			["ARJUN", "फिर सुरंगें कुएँ से जुड़ी हैं।", "Then the tunnels connect to the well."],
		],
		"outro": [
			["INSPECTOR VIKRAM", "जो कुछ भी उस कुएँ में है, वह मेरी बेटी नहीं है।", "Whatever is in that well is not my daughter."],
			["MEERA", "वह मेरी बहन है। और वह तुम्हारी मदद कर सकती है।", "She is my sister. And she can help you."],
			["ARJUN", "तुमने अब तक क्यों नहीं बताया?", "Why did you not tell me until now?"],
		],
		"steps": [
			{"id": "evidence", "type": "collect", "item": "evidence", "count": 3, "text": "Recover three pieces of evidence", "text_hi": "तीन सबूत इकट्ठे करो"},
			{"id": "bells", "type": "puzzle", "puzzle": "school_bells", "text": "Ring the four bells in the register's order", "text_hi": "रजिस्टर के क्रम में चार घंटियाँ बजाओ"},
			{"id": "basement", "type": "reach", "target": "basement", "text": "Reach the undercroft stairs", "text_hi": "तहखाने की सीढ़ियों तक पहुँचो",
				"on_complete": [{"action": "spawn", "enemy": "shadow", "at": ["corridor"], "count": 2},
					{"action": "chapter_end"}]},
		],
		"pickups": [["evidence", "evidence1"], ["evidence", "evidence2"], ["evidence", "evidence3"], ["battery", "lab"], ["bandage", "office"], ["matchbox", "class7"]],
		"npcs": [["vikram", "office"]],
		"enemies": [["haunted_child", "class1"], ["haunted_child", "class2"], ["haunted_child", "corridor"]],
		"collectible": ["child_notebook", "class7"],
		"hint": "The register hangs beside the blackboard.",
	},
	{
		"id": 6, "level": "mahal", "spawn": "tunnel_gate",
		"title": "The Service Tunnels", "title_hi": "सुरंगें",
		"subtitle": "Chapter VII", "time": 1.10, "weather": "none", "music": "tension",
		"objective": "Open the floodgate and reach the hidden chamber.",
		"intro": [
			["MEERA", "ये सुरंगें हवेली की नींव से मंदिर तक जाती हैं। ब्रिटिशों ने इन्हें बनवाया था।", "These tunnels run from the haveli's foundation to the temple. The British had them built."],
			["ARJUN", "और तुमने इन्हें कैसे खोजा?", "And how did you find them?"],
			["MEERA", "मैं यहाँ पैदा हुई थी। मेरा नाम उस कुएँ में लिखा है।", "I was born here. My name is written in that well."],
		],
		"outro": [
			["NARRATOR", "दीवार पर तीन नाम थे। तीसरा नाम अर्जुन का था — दो सौ साल पुरानी स्याही में।", "There were three names on the wall. The third was Arjun's — in two-hundred-year-old ink."],
			["ARJUN", "यह नाम... मेरा नाम क्यों है?", "This name... why is it mine?"],
			["MEERA", "क्योंकि तुम पहले भी यहाँ आए थे।", "Because you have been here before."],
		],
		"steps": [
			{"id": "wheel", "type": "collect", "item": "valve_wheel", "count": 1, "text": "Find the iron valve wheel", "text_hi": "लोहे का वाल्व चक्र खोजो",
				"on_complete": [{"action": "spawn", "enemy": "pishach", "at": ["wave1"], "count": 1},
					{"action": "spawn", "enemy": "pishach", "at": ["wave3"], "count": 1},
					{"action": "spawn", "enemy": "shadow", "at": ["wave2"], "count": 1},
					{"action": "subtitle", "speaker": "MEERA", "hi": "उन्हें मत जगाओ... वे जाग गए।", "en": "Do not wake them... they are awake."}]},
			{"id": "valves", "type": "interact", "target": "valve", "count": 3, "text": "Turn the three pressure valves", "text_hi": "तीन दबाव वाल्व घुमाओ"},
			{"id": "gate", "type": "interact", "target": "floodgate", "text": "Open the floodgate", "text_hi": "बाढ़ द्वार खोलो",
				"on_complete": [{"action": "spawn", "enemy": "chudail", "at": ["tunnel_gate"], "count": 1},
					{"action": "music", "track": "chase"}]},
			{"id": "chamber", "type": "reach", "target": "chamber", "text": "Reach the hidden chamber", "text_hi": "गुप्त कक्ष तक पहुँचो"},
			{"id": "escape", "type": "reach", "target": "tunnel_exit", "text": "Escape the flooding tunnel", "text_hi": "बहती सुरंग से भागो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["valve_wheel", "wheel"], ["battery", "wave1"], ["bandage", "wave2"], ["battery", "wave3"]],
		"npcs": [],
		"enemies": [],
		"collectible": ["tunnel_map", "chamber"],
		"hint": "Red lights mark the valves that still hold pressure.",
	},
	{
		"id": 7, "level": "mahal", "spawn": "gallery_enter",
		"title": "The Hidden Shrine", "title_hi": "गुप्त देवस्थान",
		"subtitle": "Chapter VIII", "time": 1.14, "weather": "none", "music": "mystic",
		"objective": "Place the four relics and face the Rakt Chudail.",
		"intro": [
			["BABA RUDRANATH", "उत्तर की गैलरी से जाओ। रास्ते में जो दिखे, उससे बात मत करना।", "Go through the north gallery. Whatever appears on the way — do not speak to it."],
			["MEERA", "मैं तुम्हारे साथ चलूँगी।", "I will walk with you."],
			["ARJUN", "नहीं। अगर मैं वापस न आया, तो हवेली छोड़ देना।", "No. If I do not return, leave the haveli."],
		],
		"outro": [
			["CHUDAIL", "तुमने मुझे छुरा नहीं, अपनी याद दी। अब मैं तुम्हें कभी नहीं छोड़ूँगी।", "You gave me memory, not a blade. Now I will never leave you."],
			["BABA RUDRANATH", "गुप्त देवस्थान का द्वार खुल गया। नीचे आँगन के बरगद के पास जाओ। वहीं अंत है।", "The hidden shrine is open. Go down to the banyan in the aangan. There is the end."],
		],
		"steps": [
			{"id": "climb", "type": "reach", "target": "wp1", "text": "Cross the north gallery", "text_hi": "उत्तर की गैलरी पार करो"},
			{"id": "wind", "type": "reach", "target": "wp2", "text": "Pass the mirror corridor", "text_hi": "आईनों की गलियारे से गुज़रो"},
			{"id": "gate", "type": "reach", "target": "wp3", "text": "Reach the hidden shrine", "text_hi": "गुप्त देवस्थान तक पहुँचो"},
			{"id": "relics", "type": "collect", "item": "relic", "count": 4, "text": "Place four relics on the shrine altar", "text_hi": "वेदी पर चार अवशेष रखो",
				"on_complete": [{"action": "spawn", "enemy": "rakt_chudail", "at": ["shrine_top"], "count": 1},
					{"action": "music", "track": "boss"},
					{"action": "subtitle", "speaker": "CHUDAIL", "hi": "तुमने मेरे अवशेष चुरा लिए। अब मैं तुम्हारी आत्मा लूँगी।", "en": "You stole my relics. Now I will take your soul."}]},
			{"id": "boss", "type": "kill", "tag": "boss", "count": 1, "text": "Survive the Rakt Chudail", "text_hi": "रक्त चुड़ैल का सामना करो",
				"on_complete": [{"action": "chapter_end"}]},
		],
		"pickups": [["relic", "relic1"], ["relic", "relic2"], ["relic", "relic3"], ["relic", "relic4"], ["battery", "wp2"], ["bandage", "shrine_top"]],
		"npcs": [],
		"enemies": [["temple_guardian", "wp1"], ["temple_guardian", "wp2"]],
		"collectible": ["trishul_fragment", "shrine_top"],
		"hint": "The relics are drawn to the red light.",
	},
	{
		"id": 8, "level": "mahal", "spawn": "finale_enter",
		"title": "The Cursed Banyan", "title_hi": "शापित बरगद",
		"subtitle": "Final Chapter", "time": 1.22, "weather": "none", "music": "boss",
		"objective": "End the curse of Devrajpur inside the haveli.",
		"intro": [
			["NARRATOR", "आँगन के बरगद के नीचे दस हज़ार जड़ें हैं, और हर जड़ में एक नाम।", "Beneath the banyan in the aangan are ten thousand roots, and in every root a name."],
			["MEERA", "यहाँ मेरी बहन ने अपना नाम लिखा था। अब तुम्हारा नाम लिखा जाएगा।", "Here my sister wrote her name. Now yours will be written."],
			["ARJUN", "तो मैं इसे खत्म करूँगा।", "Then I will end it."],
		],
		"outro": [
			["NARRATOR", "हवेली की रात खत्म हुई। पर हर अंत एक नई शुरुआत है।", "The night of the haveli ended. But every ending is a new beginning."],
		],
		"steps": [
			{"id": "banyan", "type": "reach", "target": "banyan", "text": "Reach the cursed banyan", "text_hi": "शापित बरगद तक पहुँचो",
				"on_complete": [{"action": "spawn", "enemy": "shadow", "at": ["shadow1", "shadow2"], "count": 2},
					{"action": "spawn", "enemy": "rakt_chudail", "at": ["anchor2"], "count": 1},
					{"action": "music", "track": "boss"},
					{"action": "subtitle", "speaker": "CHUDAIL", "hi": "स्वागत है, अर्जुन। तुम्हारी जगह तैयार है।", "en": "Welcome, Arjun. Your place is ready."}]},
			{"id": "anchors", "type": "interact", "target": "anchor", "count": 3, "text": "Smash the three blood anchors", "text_hi": "तीन रक्त-खूँटों को तोड़ो"},
			{"id": "boss", "type": "kill", "tag": "boss", "count": 1, "text": "Destroy the Rakt Chudail", "text_hi": "रक्त चुड़ैल को नष्ट करो"},
			{"id": "choice", "type": "choice", "choice": "ending", "text": "Choose the fate of Devrajpur", "text_hi": "देवराजपुर का भाग्य चुनो"},
		],
		"pickups": [["bandage", "ruin1"], ["battery", "ruin2"]],
		"npcs": [],
		"enemies": [],
		"collectible": [],
		"hint": "The roots bleed when the anchors break.",
	},
]

const ITEMS := {
	"oil_lamp": {"name": "Oil Lamp", "name_hi": "दीया", "desc": "A clay diya, still warm.", "icon": "lamp"},
	"matchbox": {"name": "Matchbox", "name_hi": "माचिस", "desc": "Damp, but usable.", "icon": "match"},
	"diary_page": {"name": "Diary Page", "name_hi": "डायरी का पन्ना", "desc": "The ink moves when you blink.", "icon": "page"},
	"offering": {"name": "Offering", "name_hi": "भेंट", "desc": "Flowers, kumkum and a copper coin.", "icon": "offering"},
	"herb": {"name": "Kalmegh Herb", "name_hi": "कालमेघ", "desc": "Bitter. Baba says it wards off pishach.", "icon": "herb"},
	"bone": {"name": "Charnel Bone", "name_hi": "हड्डी", "desc": "Still warm.", "icon": "bone"},
	"evidence": {"name": "Evidence", "name_hi": "सबूत", "desc": "A child's shoe, a badge, a bloodied register page.", "icon": "evidence"},
	"valve_wheel": {"name": "Valve Wheel", "name_hi": "वाल्व चक्र", "desc": "Heavy iron. Fits the pressure valves.", "icon": "gear"},
	"relic": {"name": "Relic", "name_hi": "अवशेष", "desc": "One of four objects that bind the curse.", "icon": "relic"},
	"bandage": {"name": "Bandage", "name_hi": "पट्टी", "desc": "Restores 40 health.", "icon": "bandage", "use": "heal"},
	"battery": {"name": "Battery", "name_hi": "बैटरी", "desc": "Restores 50% flashlight charge.", "icon": "battery", "use": "battery"},
	"knife": {"name": "Rusted Knife", "name_hi": "चाकू", "desc": "Your grandfather's knife.", "icon": "knife"},
	"trishul": {"name": "Trishul of Kali", "name_hi": "काली का त्रिशूल", "desc": "Cold as a river stone. Strikes ghosts.", "icon": "trishul"},
}

const COLLECTIBLES := {
	"locket": {"name": "Meera's Locket", "name_hi": "मीरा का लॉकेट", "chapter": 0},
	"royal_seal": {"name": "Haveli Seal", "name_hi": "हवेली की मुहर", "chapter": 1},
	"kali_eye": {"name": "Eye of Kali", "name_hi": "काली की आँख", "chapter": 2},
	"bone_flute": {"name": "Bone Flute", "name_hi": "हड्डी की बाँसुरी", "chapter": 3},
	"vikram_badge": {"name": "Vikram's Badge", "name_hi": "विक्रम का बैज", "chapter": 4},
	"child_notebook": {"name": "Class VII Notebook", "name_hi": "कक्षा सात की कॉपी", "chapter": 5},
	"tunnel_map": {"name": "Tunnel Map", "name_hi": "सुरंग का नक्शा", "chapter": 6},
	"trishul_fragment": {"name": "Broken Trishul Tip", "name_hi": "टूटा त्रिशूल", "chapter": 7},
}

const ENDINGS := {
	"sacrifice": {"title": "THE SACRIFICE", "title_hi": "बलिदान", "desc": "Arjun binds the curse to his own name and stays behind so Devrajpur can see morning."},
	"severance": {"title": "THE SEVERANCE", "title_hi": "विच्छेद", "desc": "With every relic gathered, the trishul cuts the banyan's heart. The village is free — and empty."},
	"embrace": {"title": "THE NEW RAKT CHUDAIL", "title_hi": "नई रक्त चुड़ैल", "desc": "Arjun takes Meera's hand. The banyan blooms red. Devrajpur has a new guardian."},
}

const HAVELI_SYMBOLS := ["त्रि", "काली", "रक्त", "शूल"]
const HAVELI_ANSWER := [2, 0, 3, 1]
const BELL_ANSWER := [2, 0, 3, 1]

static func count() -> int:
	return CHAPTERS.size()


static func preset_name(index: int) -> String:
	var names := ["Story", "Survival", "Nightmare"]
	return names[clampi(index, 0, 2)]


static func get_chapter(index: int) -> Dictionary:
	if index < 0 or index >= CHAPTERS.size():
		return {}
	return CHAPTERS[index]


static func level_for(index: int) -> String:
	var c := get_chapter(index)
	return String(c.get("level", "village"))


static func item(id: String) -> Dictionary:
	return ITEMS.get(id, {"name": id, "name_hi": id, "desc": "", "icon": "page"})


static func collectible(id: String) -> Dictionary:
	return COLLECTIBLES.get(id, {"name": id, "name_hi": id, "chapter": 0})


static func ending(id: String) -> Dictionary:
	return ENDINGS.get(id, {})
