extends RefCounted

# Story beats share chapter numbers where several activities happen at the same destination.
const CHAPTERS = [
	{"location":"California • Loading day", "tag":"01 / HORSE POWER", "scene":"tow", "lines":[
		["Hannah","Behold, my 1985 Westfalia. Forty-ish years of German engineering and only 300 spots of rust!"],
		["Hannah","We need to get her north to the Rogue Valley. But I'm not sure she'll have enough horsepower to make it over the pass! Ittai, help me load her onto this tow truck!"],
		["Horse with no name","*Neighs with the solemnity of a strange-looking horse who once pulled a wagon all the way to Central Point.*"],
		["Hannah","We're going to need a little extra battery power. Fortunately, I have exactly one horse."],
		["Hannah","A horse with no name, a Westy with no charge, and sixty feet of trailer. What could possibly go wrong?"]],
		"key":"H","verb":"Turn the key","items":["A tired starter motor. Not quite.","Still no ignition. Time for some horse power!","The engine catches. WE HAVE IGNITION!","Safely aboard the 60-foot trailer!"],"effect":"tow"},
	{"location":"Rogue Valley • Matt's workshop", "tag":"02 / THE GREAT UN-CAMPERING", "scene":"garage","lines":[
		["Hannah","We made it to Oregon! The Westy has traveled 400-ish miles without using a single drop of her own gas."],
		["Matt","Ah, the Westfalia. Let's get everything out cleanly. What are we saving?"],
		["Hannah","Everything! The seats, the sink, the stove, the cabinetry... I think we can sell these parts to another Vanagon person."],
		["Matt","So my job is to remove a whole camper without removing its resale value."],
		["Hannah","Precisely. The asking price is an extremely competitive... zero dollars."],
		["Matt","That's an incredible margin on my labor."]],
		"key":"U","verb":"Help Matt remove the camper parts","items":["Seat and bed platform carefully removed.","Sink and stove module carefully removed.","Camper cabinet removed without breaking the good hardware.","Fridge and remaining fittings inventoried. Sold for the grand total of $0!"],"effect":"remove"},
	{"location":"Rich's carpentry shop • Oregon","tag":"03 / MEASURE TWICE","scene":"build","lines":[
		["Hannah","Dad, Mom, look what we brought! One empty van, zero dollars' worth of profit, and a dream."],
		["Rich","INCREDIBLE! I have measured this in six places. It is six different widths."],
		["Hannah","That's the charm, Dad. Organic curves."],
		["Rich","That's not what a carpenter calls it."],
		["Kim","I can already imagine the flowers and all the lovely vintage clothes."],
		["Rich","Let's pick the finish for these custom cabinets. Then I can make the shelf, display rail and storage fit the vehicle."],
		["Hannah","I want '1970s boutique' rather than '1970s doctor's waiting room.' Can we do that?"]],
		"choices":[["Warm honey wood","Rich: Good. Warm tones, the natural grain.\nHannah: Like a little time capsule, but with hangers.","honey"],["Deep walnut","Rich: Rich walnut. Very good name for a finish.\nHannah: You're going to put that on the invoice, aren't you?","walnut"]]},
	{"location":"Rich's carpentry shop • The custom build","tag":"03 / SAWDUST & SUCCESS","scene":"build","lines":[
		["Rich","First, we make a template. Then a dry fit. Then we actually build it."],
		["Hannah","Dad, I asked for a clothing rack. Why do these plans look like you're building a submarine?"],
		["Rich","That's the advanced schematics."],
		["Kim","Have I mentioned how wonderful it is that you're doing all this? Also, I brought snacks."],
		["Rich","A cabinet that fits a Vanagon AND has perfectly aligned drawers? Now that is a Christmas miracle."]],
		"key":"T","verb":"Help Rich build the interior","items":["Template traced along the awkward curved wall.","Panels cut and dry-fitted. No heroic hammering required.","Storage drawers fitted, they slide in and out with buttery grace.","Clothing rail and display shelves mounted.","Finish applied. INCREDIBLE! Rich's hours of painstaking carpentry have made the dream real."],"effect":"build"},
	{"location":"Rich's place • Kim's finishing touches","tag":"03 / THE VIBE DEPARTMENT","scene":"style","lines":[
		["Kim","It's lovely! But it's missing something living."],
		["Hannah","A customer?"],
		["Kim","A flower! And a bit of color. And let's make sure your first outfit display is irresistible."],
		["Hannah","I think we have the best boutique styling team in southern Oregon."]],
		"choices":[["Desert rose & sunflowers","Kim: A little golden glow.\nHannah: The van is officially in its floral era.","rose"],["Dusty teal & lavender","Kim: Cool colors, vintage softness.\nHannah: The van looks cooler than I do.","teal"]]},
	{"location":"Rich's place • Kim's flower station","tag":"03 / FLOWER POWER","scene":"style","lines":[
		["Kim","I'll trim the stems and put our bouquet right by the display. Every boutique needs a little joy."],
		["Hannah","Perfect. Flowers that don't need a parking permit."]],
		"key":"B","verb":"Help Kim arrange the bouquet","items":["Stems trimmed and bouquet ready to carry.","Bouquet placed in the Westy. Now it's truly a boutique!"],"effect":"floral"},
	{"location":"Rich's place • Stock the shop","tag":"03 / LONELY HEARTS VINTAGE","scene":"style","lines":[
		["Hannah","Inventory time! Let's get the first vintage collection ready."],
		["Rich","INCREDIBLE!"],
		["Kim","And the flowers?"],
		["Hannah","Yes, Mom. The flowers are part of the brand now."]],
		"key":"F","verb":"Style and stock the pop-up","items":["A curated rack of denim and corduroy.","Vintage dresses hung and spaced.","Accessories arranged on the finished shelf.","Price tags, mirror and the Lonely Hearts sign."],"effect":"stock"},
	{"location":"The first pop-up","tag":"04 / THE CHRISTMAS MIRACLE","scene":"opening","lines":[
		["Hannah","We did it. From a van on a trailer, to a rolling vintage boutique!"],
		["Matt","And one whole camper interior sold for exactly zero dollars."],
		["Rich","INCREDIBLE! Look at the drawers. Nobody needs to look at the drawers but they SHOULD look at the drawers."],
		["Kim","Let the people in! The flowers are ready."],
		["Horse with no name","*Neighs at a customer. Immediately promoted to marketing department.*"],
		["Hannah","Thank you for all those hours of painstaking work, making every little piece fit just right, and for welcoming us so warmly. Thank you so much for making my dream real."],
		["Hannah","Welcome to Lonely Hearts Vintage. May your clothes be vintage, your adventures new, and your van always start."]],
		"key":"H","verb":"Open for business","items":["Doors open. The first customer is in!"],"effect":"open"}
]
