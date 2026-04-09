#!/usr/bin/env python3
"""Build canonical-ingredients.json from recipes.json and report coverage."""
import json, re
from collections import Counter

RECIPES = '/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json'
OUT = '/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/canonical-ingredients.json'

STAPLES = {'salt','pepper','black pepper','water','olive oil','canola oil','vegetable oil',
           'baking soda','baking powder','cornstarch','cooking spray','parchment paper',
           'oil','frying oil','oil for frying','vegetable oil for frying','extra virgin olive oil',
           'ground black pepper','kosher salt','sea salt','coarse salt','flaky sea salt',
           'coarse sea salt','coarsely ground black pepper','white pepper','salt pepper',
           'bicarbonate of soda','corn starch','potato starch','warm water','cold water',
           'boiling water','hot water','ice water','salt and pepper',
           'black pepper, freshly ground','freshly ground black pepper','vegetable oil, for frying',
           'vegetable oil, for deep frying','vegetable oil, plus extra for frying',
           'vegetable oil, plus extra for cooking','oil for deep frying','oil, for frying'}

def strip_qty(s):
    s = s.lower().strip()
    s = re.sub(r'^(about|approximately|approx\.?)\s+', '', s)
    s = re.sub(r'^\d+[\d./\s-]*\s*(g|kg|ml|l|oz|lb|lbs|cup|cups|tbsp|tsp|pound|pounds|ounces?|liters?|milliliters?|grams?|kilograms?)\b\s*', '', s)
    s = re.sub(r'^\d+[\d./\s-]*\s+', '', s)
    return s.strip()

def norm_for_match(s):
    s = strip_qty(s)
    s = re.sub(r'\s*\([^)]*\)\s*', ' ', s)
    s = re.sub(r',\s*for\s+.*$','',s)
    s = re.sub(r',\s*plus\s+.*$','',s)
    s = re.sub(r'\s+for\s+(frying|garnish|serving|dusting|greasing|brushing|topping|coating|drizzling|decoration|deep frying|deep-frying|cooking|filling).*$','',s)
    s = re.sub(r',\s*$','',s)
    s = re.sub(r',\s*to taste.*$','',s)
    s = s.replace('&',' and ')
    s = s.replace('è','e').replace('é','e').replace('ê','e').replace('ñ','n').replace('ô','o').replace('á','a').replace('í','i').replace('ó','o').replace('ú','u').replace('ç','c').replace('ü','u').replace('ö','o').replace('ä','a')
    s = re.sub(r'[^\w\s,\'-]',' ',s)
    s = re.sub(r'\s+',' ',s).strip()
    return s

C = []
def add(id, name, cat, emoji, aliases, parent=None, subs=None):
    C.append({'id': id, 'displayName': name, 'category': cat, 'emoji': emoji,
              'aliases': sorted(set(a.lower().strip() for a in aliases)),
              'parent': parent, 'substitutes': subs or []})

# ========== PRODUCE ==========
add('garlic','Garlic','produce','G',
    ['garlic','garlic cloves','clove of garlic','cloves of garlic','garlic clove','cloves',
     'garlic, minced','garlic, sliced','garlic, crushed','garlic, chopped','garlic, finely chopped',
     'garlic, grated','garlic, smashed','garlic, peeled','minced garlic','crushed garlic','chopped garlic',
     'fresh garlic','garlic cloves, minced','garlic cloves, crushed','garlic cloves, sliced',
     'garlic cloves, chopped'])
add('garlic_powder','Garlic Powder','spices','',['garlic powder','granulated garlic'])
add('ginger','Ginger','produce','',
    ['ginger','fresh ginger','ginger root','fresh ginger, grated','ginger, grated','grated ginger',
     'ginger, minced','minced ginger','ginger, sliced','fresh ginger, minced','fresh ginger, sliced',
     'ginger, julienned','young ginger'])
add('ginger_garlic_paste','Ginger-Garlic Paste','condiments','',['ginger-garlic paste','ginger garlic paste'])
add('onion','Onion','produce','',
    ['onion','onions','yellow onion','yellow onions','brown onion','brown onions','white onion','white onions',
     'onion, diced','onion, chopped','onion, sliced','onion, finely diced','onion, finely chopped',
     'onion, thinly sliced','onion, minced','onion, grated','onions, diced','onions, chopped','onions, sliced',
     'onions, finely chopped','onions, thinly sliced','medium onion','large onion','small onion',
     'spanish onion','sweet onion'])
add('red_onion','Red Onion','produce','',
    ['red onion','red onions','red onion, sliced','red onion, diced','red onion, finely chopped',
     'red onion, thinly sliced','red onion, chopped'], parent='onion')
add('shallot','Shallot','produce','',
    ['shallot','shallots','shallot, minced','shallots, minced','shallots, sliced','shallots, finely chopped',
     'shallots, chopped','shallots, thinly sliced','french shallots'], parent='onion', subs=['onion'])
add('fried_shallots','Fried Shallots','pantry','',['fried shallots','crispy fried shallots','crispy shallots'])
add('green_onion','Green Onion','produce','',
    ['green onion','green onions','green onion, sliced','green onions, sliced','green onions, chopped',
     'green onions (scallions)','green onions (scallions), finely sliced','scallion','scallions',
     'scallions, sliced','scallions, chopped','spring onion','spring onions','spring onions, sliced',
     'spring onions, chopped'])
add('pearl_onion','Pearl Onion','produce','',['pearl onions','pearl onion','baby onions'], parent='onion')

add('tomato','Tomato','produce','',
    ['tomato','tomatoes','fresh tomato','fresh tomatoes','ripe tomato','ripe tomatoes','vine tomato',
     'vine tomatoes','heirloom tomato','heirloom tomatoes','tomatoes, diced','tomatoes, chopped',
     'tomatoes, sliced','tomatoes, crushed','tomatoes, pureed','tomatoes, peeled','tomatoes, peeled and chopped',
     'tomatoes, quartered','tomatoes, wedged','tomatoes, grated','tomatoes, finely chopped',
     'tomatoes, roughly chopped','tomato, diced','tomato, chopped','tomato, sliced','tomato, grated',
     'tomato, quartered','beefsteak tomato','beefsteak tomatoes'])
add('roma_tomato','Roma Tomato','produce','',
    ['roma tomato','roma tomatoes','roma tomatoes, diced','plum tomato','plum tomatoes',
     'roma tomatoes, chopped','roma tomatoes, sliced'], parent='tomato', subs=['tomato'])
add('cherry_tomato','Cherry Tomato','produce','',
    ['cherry tomato','cherry tomatoes','grape tomato','grape tomatoes','cherry tomatoes, halved'],
    parent='tomato', subs=['tomato'])
add('canned_tomato','Canned Tomatoes','pantry','',
    ['canned tomatoes','canned whole tomatoes','whole peeled tomatoes','whole tomatoes','tinned tomatoes',
     'canned diced tomatoes','diced tomatoes','tomatoes in juice','plum tomatoes canned'])
add('crushed_tomato','Crushed Tomatoes','pantry','',
    ['crushed tomatoes','canned crushed tomatoes','crushed san marzano tomatoes','san marzano tomatoes',
     'san marzano tomatoes, crushed'], subs=['canned_tomato'])
add('tomato_paste','Tomato Paste','pantry','',
    ['tomato paste','double concentrate tomato paste','concentrated tomato paste','tomato puree paste'])
add('tomato_passata','Tomato Passata','pantry','',['tomato passata','passata','sieved tomatoes','tomato puree'])
add('tomato_sauce','Tomato Sauce','pantry','',['tomato sauce','canned tomato sauce'])
add('sun_dried_tomato','Sun-dried Tomato','pantry','',['sun-dried tomatoes','sun dried tomatoes','sundried tomatoes'])

add('potato','Potato','produce','',
    ['potato','potatoes','potatoes, cubed','potatoes, diced','potatoes, peeled','potatoes, quartered',
     'potatoes, sliced','potatoes, chopped','potatoes, peeled and cubed','waxy potatoes','floury potatoes',
     'maris piper potatoes','russet potatoes','yukon gold potatoes','baby potatoes','new potatoes',
     'starchy potatoes'])
add('sweet_potato','Sweet Potato','produce','',['sweet potato','sweet potatoes','yam','yams'])

add('carrot','Carrot','produce','',
    ['carrot','carrots','carrots, diced','carrots, chopped','carrots, sliced','carrots, peeled',
     'carrots, grated','carrots, julienned','carrot, diced','carrot, grated','carrot, sliced','baby carrots'])
add('celery','Celery','produce','',
    ['celery','celery stalks','celery, diced','celery, chopped','celery, sliced','celery stalk','celery stalks, diced'])
add('cucumber','Cucumber','produce','',
    ['cucumber','cucumbers','cucumber, sliced','cucumber, diced','english cucumber','persian cucumbers'])
add('bell_pepper','Bell Pepper','produce','',
    ['bell pepper','bell peppers','red bell pepper','red bell peppers','green bell pepper','green bell peppers',
     'yellow bell pepper','yellow bell peppers','bell peppers, sliced','bell peppers, diced','capsicum',
     'red capsicum','green pepper','green peppers','red pepper','sweet pepper'])
add('jalapeno','Jalapeno','produce','',
    ['jalapeno','jalapeno peppers','jalapenos','jalapeno pepper','jalapeno, sliced','jalapeno, minced'])
add('chili_pepper','Chili Pepper','produce','',
    ['chili','chilies','chilis','chillies','red chili','red chilies','red chilli','red chillies',
     'green chili','green chilies','green chili peppers','fresh chili','fresh chilies',
     'thai chili','thai chilies','thai bird chilies','hot chili','chili pepper','chili peppers'])
add('scotch_bonnet','Scotch Bonnet','produce','',['scotch bonnet','scotch bonnet pepper','scotch bonnet peppers','habanero','habanero pepper'])
add('dried_chili','Dried Chili','spices','',
    ['dried chili','dried chilies','dried red chilies','dried red chili','dried chilis',
     'dried chili peppers','dried red chili peppers'])
add('chili_flakes','Chili Flakes','spices','',
    ['chili flakes','red chili flakes','red pepper flakes','crushed red pepper','dried red chili flakes',
     'dried chili flakes','pepper flakes','chile flakes'])

add('lemon','Lemon','produce','',
    ['lemon','lemons','lemons, juiced','lemon, juiced','lemon wedges','lemon slices','lemon, sliced'])
add('lemon_juice','Lemon Juice','produce','',['lemon juice','fresh lemon juice','juice of lemon','juice of a lemon'])
add('lemon_zest','Lemon Zest','produce','',['lemon zest','zest of lemon','zest of a lemon','grated lemon zest'])
add('lime','Lime','produce','',['lime','limes','lime wedges','lime, halved'])
add('lime_juice','Lime Juice','produce','',['lime juice','fresh lime juice','juice of lime','juice of a lime'])
add('lime_zest','Lime Zest','produce','',['lime zest','grated lime zest'])
add('orange','Orange','produce','',['orange','oranges','orange juice','orange zest','fresh orange juice'])
add('preserved_lemon','Preserved Lemon','condiments','',['preserved lemon','preserved lemons'])

add('parsley','Parsley','produce','',
    ['parsley','fresh parsley','fresh parsley, chopped','parsley, chopped','flat-leaf parsley',
     'flat leaf parsley','italian parsley','curly parsley','parsley leaves'])
add('cilantro','Cilantro','produce','',
    ['cilantro','fresh cilantro','cilantro leaves','coriander leaves','fresh coriander','coriander',
     'cilantro, chopped','fresh cilantro, chopped'])
add('basil','Basil','produce','',['basil','fresh basil','basil leaves','fresh basil leaves','thai basil','holy basil','basil, chopped'])
add('mint','Mint','produce','',['mint','fresh mint','mint leaves','fresh mint leaves','mint, chopped'])
add('dill','Dill','produce','',['dill','fresh dill','dill, chopped','fresh dill, chopped'])
add('chives','Chives','produce','',['chives','fresh chives','chives, chopped'])
add('thyme','Thyme','produce','',['thyme','fresh thyme','thyme leaves','fresh thyme leaves','thyme sprigs'])
add('rosemary','Rosemary','produce','',['rosemary','fresh rosemary','rosemary sprigs','rosemary leaves'])
add('sage','Sage','produce','',['sage','fresh sage','sage leaves'])
add('bay_leaf','Bay Leaf','spices','',['bay leaf','bay leaves','dried bay leaves'])
add('oregano','Oregano','spices','',['oregano','dried oregano','fresh oregano','mexican oregano'])
add('dried_thyme','Dried Thyme','spices','',['dried thyme'])
add('dried_mint','Dried Mint','spices','',['dried mint'])
add('marjoram','Marjoram','spices','',['marjoram','dried marjoram'])
add('herbes_de_provence','Herbes de Provence','spices','',['herbes de provence'])
add('mixed_herbs','Mixed Herbs','spices','',['herbs','mixed herbs','dried mixed herbs','fresh herbs'])

add('lemongrass','Lemongrass','produce','',['lemongrass','lemongrass stalks','lemongrass, minced','lemongrass, bruised','lemon grass'])
add('kaffir_lime_leaves','Kaffir Lime Leaves','produce','',['kaffir lime leaves','makrut lime leaves','lime leaves'])
add('galangal','Galangal','produce','',['galangal','fresh galangal','galangal, sliced'])
add('curry_leaves','Curry Leaves','produce','',['curry leaves','fresh curry leaves'])
add('pandan','Pandan Leaf','produce','',['pandan leaf','pandan leaves','pandan'])
add('vietnamese_coriander','Vietnamese Coriander','produce','',['vietnamese coriander','rau ram'])

add('spinach','Spinach','produce','',['spinach','baby spinach','fresh spinach','spinach leaves','spinach, chopped'])
add('cabbage','Cabbage','produce','',['cabbage','green cabbage','white cabbage','cabbage, shredded','cabbage, chopped'])
add('napa_cabbage','Napa Cabbage','produce','',['napa cabbage','chinese cabbage'])
add('lettuce','Lettuce','produce','',['lettuce','lettuce leaves','romaine lettuce','iceberg lettuce','butter lettuce'])
add('watercress','Watercress','produce','',['watercress'])
add('kale','Kale','produce','',['kale','kale leaves','baby kale'])
add('collard_greens','Collard Greens','produce','',['collard greens'])
add('water_spinach','Water Spinach','produce','',['water spinach','morning glory','kangkung'])
add('bok_choy','Bok Choy','produce','',['bok choy','baby bok choy','pak choi'])
add('bean_sprouts','Bean Sprouts','produce','',['bean sprouts','beansprouts','mung bean sprouts'])
add('eggplant','Eggplant','produce','',['eggplant','eggplants','aubergine','aubergines','eggplant, diced','eggplant, sliced','eggplant, cubed'])
add('zucchini','Zucchini','produce','',['zucchini','zucchinis','courgette','courgettes','zucchini, sliced','zucchini, diced'])
add('butternut_squash','Butternut Squash','produce','',['butternut squash','butternut pumpkin'])
add('pumpkin','Pumpkin','produce','',['pumpkin','pumpkin, cubed','pumpkin, diced'])
add('mushroom','Mushroom','produce','',
    ['mushrooms','mushroom','button mushrooms','cremini mushrooms','white mushrooms','mushrooms, sliced',
     'mixed wild mushrooms','wild mushrooms','portobello mushrooms','chestnut mushrooms'])
add('shiitake','Shiitake Mushroom','produce','',['shiitake','shiitake mushrooms','dried shiitake','dried shiitake mushrooms'], parent='mushroom', subs=['mushroom'])
add('corn','Corn','produce','',['corn','corn kernels','fresh corn','corn on the cob','sweetcorn','sweet corn'])
add('peas','Peas','frozen','',['peas','green peas','frozen peas','garden peas'])
add('green_beans','Green Beans','produce','',['green beans','string beans','long beans','snake beans'])
add('okra','Okra','produce','',['okra','ladys fingers','okra, sliced'])
add('cauliflower','Cauliflower','produce','',['cauliflower','cauliflower florets'])
add('broccoli','Broccoli','produce','',['broccoli','broccoli florets'])
add('daikon','Daikon','produce','',['daikon','daikon radish','daikon, grated','grated daikon','white radish'])
add('radish','Radish','produce','',['radish','radishes','red radish'])
add('avocado','Avocado','produce','',['avocado','avocados','avocado, sliced','ripe avocado'])
add('pineapple','Pineapple','produce','',['pineapple','pineapple chunks','fresh pineapple'])
add('banana','Banana','produce','',['banana','bananas','ripe bananas'])
add('plantain','Plantain','produce','',['plantain','plantains','green plantains','ripe plantains'])
add('apple','Apple','produce','',['apple','apples','granny smith apples'])
add('strawberry','Strawberry','produce','',['strawberry','strawberries'])
add('grape','Grapes','produce','',['grapes','red grapes','green grapes'])
add('mango','Mango','produce','',['mango','mangoes','ripe mango','green mango'])
add('coconut','Coconut','produce','',['coconut','fresh coconut','grated coconut','desiccated coconut','shredded coconut'])
add('papaya','Papaya','produce','',['papaya','green papaya','papaya, shredded'])
add('tamarind','Tamarind','pantry','',['tamarind','tamarind pulp','tamarind paste','tamarind concentrate'])
add('cassava','Cassava','produce','',['cassava','yuca','manioc'])
add('chayote','Chayote','produce','',['chayote'])
add('banana_leaf','Banana Leaves','produce','',['banana leaves','banana leaf'])

# ========== PROTEINS ==========
add('chicken','Chicken','proteins','',
    ['chicken','chicken pieces','chicken, cut into pieces','whole chicken','chicken meat'])
add('chicken_thigh','Chicken Thigh','proteins','',
    ['chicken thigh','chicken thighs','chicken thigh, cubed','chicken thighs, cubed','chicken thighs, diced',
     'chicken thighs, boneless','boneless chicken thighs','boneless skinless chicken thighs','chicken thighs skinless',
     'bone-in chicken thighs','chicken thighs and drumsticks','chicken thighs drumsticks'], parent='chicken')
add('chicken_breast','Chicken Breast','proteins','',
    ['chicken breast','chicken breasts','boneless chicken breast','boneless skinless chicken breast',
     'chicken breast, sliced','chicken breast, diced','chicken breast, cubed'], parent='chicken')
add('chicken_wing','Chicken Wing','proteins','',['chicken wing','chicken wings'], parent='chicken')
add('chicken_drumstick','Chicken Drumstick','proteins','',['chicken drumstick','chicken drumsticks','drumsticks'], parent='chicken')
add('ground_chicken','Ground Chicken','proteins','',['ground chicken','minced chicken','chicken mince'], parent='chicken')

add('beef','Beef','proteins','',['beef','beef, cubed','beef, sliced','stewing beef','beef stew meat','sliced beef'])
add('ground_beef','Ground Beef','proteins','',['ground beef','beef mince','minced beef','lean ground beef'], parent='beef')
add('beef_chuck','Beef Chuck','proteins','',['beef chuck','chuck roast','beef chuck, cubed','chuck steak'], parent='beef', subs=['beef'])
add('beef_brisket','Beef Brisket','proteins','',['beef brisket','brisket'], parent='beef')
add('beef_short_ribs','Beef Short Ribs','proteins','',['beef short ribs','short ribs'], parent='beef')
add('beef_sirloin','Beef Sirloin','proteins','',['beef sirloin','sirloin','sirloin steak','beef sirloin, sliced'], parent='beef')
add('beef_tenderloin','Beef Tenderloin','proteins','',['beef tenderloin','tenderloin','filet mignon'], parent='beef')
add('beef_shank','Beef Shank','proteins','',['beef shank','beef shin'], parent='beef')
add('beef_round','Beef Top Round','proteins','',['beef top round','top round','round steak'], parent='beef')
add('oxtail','Oxtail','proteins','',['oxtail','oxtails'])
add('carne_seca','Carne Seca','proteins','',['carne seca','dried beef'])

add('pork','Pork','proteins','',['pork','pork meat','pork, cubed','pork, sliced'])
add('ground_pork','Ground Pork','proteins','',['ground pork','pork mince','minced pork'], parent='pork')
add('pork_belly','Pork Belly','proteins','',['pork belly','pork belly, sliced','pork belly, cubed'], parent='pork')
add('pork_shoulder','Pork Shoulder','proteins','',['pork shoulder','pork butt','boston butt','pork shoulder, cubed'], parent='pork')
add('pork_ribs','Pork Ribs','proteins','',['pork ribs','baby back ribs','spare ribs','pork spare ribs'], parent='pork')
add('pork_loin','Pork Loin','proteins','',['pork loin','pork tenderloin'], parent='pork')
add('bacon','Bacon','proteins','',['bacon','smoked bacon','streaky bacon','bacon, chopped','bacon, diced'])
add('lardons','Lardons','proteins','',['lardons','lardons or smoked bacon','pork lardons'], subs=['bacon','pancetta'])
add('pancetta','Pancetta','proteins','',['pancetta','pancetta, diced','pancetta, cubed'], subs=['bacon','lardons'])
add('chorizo','Chorizo','proteins','',['chorizo','chorizo sausage','chorizo sausages','spanish chorizo','mexican chorizo'])
add('andouille','Andouille Sausage','proteins','',['andouille','andouille sausage'])
add('linguica','Linguica','proteins','',['linguica','linguica sausage'])
add('jamon_serrano','Jamon Serrano','proteins','',['jamon serrano','serrano ham','prosciutto'])
add('salami','Salami','proteins','',['salami','italian salami'])
add('sausage','Sausage','proteins','',['sausage','sausages','italian sausage','pork sausage','pork sausages'])

add('lamb','Lamb','proteins','',['lamb','lamb meat','lamb, cubed'])
add('ground_lamb','Ground Lamb','proteins','',['ground lamb','lamb mince','minced lamb'], parent='lamb')
add('lamb_shoulder','Lamb Shoulder','proteins','',['lamb shoulder','lamb shoulder, cubed'], parent='lamb')
add('lamb_chops','Lamb Chops','proteins','',['lamb chops','lamb rib chops','lamb loin chops'], parent='lamb')
add('lamb_leg','Leg of Lamb','proteins','',['leg of lamb','lamb leg'], parent='lamb')
add('lamb_offal','Lamb Offal','proteins','',['lamb offal','lamb liver','lamb kidneys'])
add('goat','Goat','proteins','',['goat','goat meat','goat, cubed'])
add('duck','Duck','proteins','',['duck','duck legs','duck breast','whole duck'])

add('shrimp','Shrimp','proteins','',
    ['shrimp','prawns','prawn','shrimp, peeled','shrimp, peeled and deveined','raw shrimp','large shrimp',
     'jumbo shrimp','king prawns','tiger prawns','peeled shrimp'])
add('dried_shrimp','Dried Shrimp','pantry','',['dried shrimp','dried prawns'])
add('shrimp_paste','Shrimp Paste','condiments','',['shrimp paste','belacan','terasi'])
add('fish','White Fish','proteins','',
    ['fish','white fish','firm white fish','fish fillets','white fish fillets','fish fillet','snapper',
     'sea bass','sea bass or snapper','tilapia','cod','haddock','pollock','halibut'])
add('salmon','Salmon','proteins','',['salmon','salmon fillet','salmon fillets','fresh salmon','ikura salmon roe'])
add('tuna','Tuna','proteins','',['tuna','tuna fillet','canned tuna','tuna steak'])
add('salt_cod','Salt Cod','proteins','',['salt cod','bacalao','bacalhau'])
add('squid','Squid','proteins','',['squid','calamari','squid, cleaned','squid tubes'])
add('octopus','Octopus','proteins','',['octopus','octopus, cleaned'])
add('clams','Clams','proteins','',['clams','fresh clams','clams, scrubbed'])
add('mussels','Mussels','proteins','',['mussels','fresh mussels','mussels, cleaned'])
add('crab','Crab','proteins','',['crab','crab meat','crabmeat','fresh crab'])
add('lobster','Lobster','proteins','',['lobster','lobster meat','lobster tail'])
add('scallops','Scallops','proteins','',['scallops','sea scallops'])
add('anchovies','Anchovies','pantry','',['anchovies','anchovy','anchovy fillets','salted anchovies'])
add('pork_pate','Pork Pate','proteins','',['pork pate','pate','pork aspic jelly'])

add('tofu','Tofu','proteins','',['tofu','firm tofu','silken tofu','soft tofu','extra firm tofu','tofu, cubed'])
add('fried_tofu','Fried Tofu','proteins','',['fried tofu','deep-fried tofu','tofu puffs'], parent='tofu')

add('eggs','Eggs','proteins','',
    ['egg','eggs','egg, beaten','eggs, beaten','large egg','large eggs','whole eggs','beaten eggs',
     'egg yolk','egg yolks','yolks','egg white','egg whites','hard-boiled eggs','boiled eggs',
     'soft-boiled eggs','poached eggs','raw eggs'])

# ========== DAIRY ==========
add('butter','Butter','dairy','',
    ['butter','unsalted butter','salted butter','butter, melted','butter, softened','melted butter',
     'softened butter','cold butter'])
add('ghee','Ghee','dairy','',['ghee','clarified butter'])
add('niter_kibbeh','Niter Kibbeh','dairy','',['niter kibbeh','niter kibbeh (spiced butter)','spiced butter','ethiopian spiced butter'])
add('milk','Milk','dairy','',['milk','whole milk','full-fat milk','2% milk','skim milk','low-fat milk','fresh milk'])
add('evaporated_milk','Evaporated Milk','pantry','',['evaporated milk'])
add('condensed_milk','Sweetened Condensed Milk','pantry','',['condensed milk','sweetened condensed milk'])
add('buttermilk','Buttermilk','dairy','',['buttermilk'])
add('heavy_cream','Heavy Cream','dairy','',['heavy cream','double cream','whipping cream','heavy whipping cream','thickened cream'])
add('cream','Cream','dairy','',['cream','single cream','light cream','pouring cream'])
add('sour_cream','Sour Cream','dairy','',['sour cream'])
add('creme_fraiche','Creme Fraiche','dairy','',['creme fraiche'])
add('yogurt','Yogurt','dairy','',['yogurt','yoghurt','greek yogurt','plain yogurt','full-fat yogurt','thick greek yogurt','natural yogurt'])
add('mexican_crema','Mexican Crema','dairy','',['mexican crema','crema'])
add('cream_cheese','Cream Cheese','dairy','',['cream cheese'])
add('mascarpone','Mascarpone','dairy','',['mascarpone','mascarpone cheese'])
add('ricotta','Ricotta','dairy','',['ricotta','ricotta cheese'])
add('mozzarella','Mozzarella','dairy','',['mozzarella','mozzarella cheese','fresh mozzarella','buffalo mozzarella','shredded mozzarella'])
add('parmesan','Parmesan','dairy','',['parmesan','parmesan cheese','parmigiano','parmigiano-reggiano','parmigiano reggiano','grated parmesan'])
add('pecorino','Pecorino','dairy','',['pecorino','pecorino romano','pecorino romano, finely grated','pecorino cheese'])
add('cheddar','Cheddar','dairy','',['cheddar','cheddar cheese','sharp cheddar','aged cheddar','grated cheddar'])
add('feta','Feta','dairy','',['feta','feta cheese','crumbled feta'])
add('gruyere','Gruyere','dairy','',['gruyere','gruyere grated','gruyere cheese'])
add('queso_fresco','Queso Fresco','dairy','',['queso fresco','fresh cheese'])
add('cotija','Cotija','dairy','',['cotija','cotija cheese'])
add('paneer','Paneer','dairy','',['paneer','paneer cheese','paneer, cubed'])
add('kasar','Kasar','dairy','',['kasar','kasar cheese'])
add('cheese','Cheese','dairy','',['cheese','grated cheese','shredded cheese','hard cheese'])

# ========== GRAINS ==========
add('flour','All-Purpose Flour','baking','',
    ['flour','all-purpose flour','all purpose flour','plain flour','white flour','ap flour'])
add('bread_flour','Bread Flour','baking','',['bread flour','strong flour','high-gluten flour'])
add('self_raising_flour','Self-Raising Flour','baking','',['self-raising flour','self raising flour','self-rising flour'])
add('rice_flour','Rice Flour','baking','',['rice flour','white rice flour'])
add('glutinous_rice_flour','Glutinous Rice Flour','baking','',['glutinous rice flour','sweet rice flour'])
add('semolina','Semolina','grains','',['semolina','fine semolina','semolina flour'])
add('masa_harina','Masa Harina','grains','',['masa harina','corn masa flour'])
add('manioc_flour','Manioc Flour','grains','',['manioc flour','cassava flour','farofa'])
add('chickpea_flour','Chickpea Flour','grains','',['chickpea flour','gram flour','besan'])
add('dumpling_flour','Dumpling Flour','grains','',['dumpling flour'])
add('tapioca_starch','Tapioca Starch','baking','',['tapioca starch','tapioca flour'])

add('rice','White Rice','grains','',
    ['rice','white rice','long-grain rice','long grain rice','long-grain white rice','medium-grain rice',
     'uncooked rice','steamed rice','cooked rice'])
add('jasmine_rice','Jasmine Rice','grains','',['jasmine rice','thai jasmine rice'], parent='rice')
add('basmati_rice','Basmati Rice','grains','',['basmati rice','long-grain basmati rice'], parent='rice')
add('short_grain_rice','Short-Grain Rice','grains','',
    ['short-grain rice','short grain rice','japanese rice','japanese short-grain rice','sushi rice','calrose rice'],
    parent='rice')
add('arborio_rice','Arborio Rice','grains','',['arborio rice','risotto rice','carnaroli rice','bomba rice','bomba or calasparra rice','calasparra rice'], parent='rice')
add('glutinous_rice','Glutinous Rice','grains','',['glutinous rice','sticky rice','sweet rice'], parent='rice')
add('day_old_rice','Day-Old Rice','grains','',['day-old rice','day old rice','day-old jasmine rice','leftover rice'])

add('pasta','Pasta','grains','',
    ['pasta','spaghetti','linguine','fettuccine','penne','rigatoni','macaroni','elbow macaroni',
     'spaghetti or tonnarelli','tonnarelli','bucatini','farfalle','orecchiette','tagliatelle','ziti',
     'angel hair','dried pasta'])
add('rice_noodles','Rice Noodles','grains','',
    ['rice noodles','flat rice noodles','wide rice noodles','thin rice noodles','rice vermicelli','vermicelli'])
add('glass_noodles','Glass Noodles','grains','',['glass noodles','cellophane noodles','mung bean noodles','bean thread noodles'])
add('egg_noodles','Egg Noodles','grains','',['egg noodles','chinese egg noodles'])
add('udon','Udon Noodles','grains','',['udon','udon noodles'])
add('ramen','Ramen Noodles','grains','',['ramen','ramen noodles'])
add('soba','Soba Noodles','grains','',['soba','soba noodles'])
add('rice_paper','Rice Paper Wrappers','grains','',['rice paper','rice paper wrappers','spring roll wrappers'])
add('wonton_wrappers','Wonton Wrappers','grains','',['wonton wrappers','dumpling wrappers'])

add('bread','Bread','grains','',['bread','white bread','day-old bread','stale bread','crusty bread','bread slices','sourdough bread'])
add('baguette','Baguette','grains','',['baguette','french baguette','vietnamese baguette','banh mi baguette'])
add('pita','Pita Bread','grains','',['pita','pita bread','pitas'])
add('tortilla','Tortilla','grains','',['tortilla','tortillas','corn tortillas','flour tortillas'])
add('breadcrumbs','Breadcrumbs','grains','',['breadcrumbs','bread crumbs','fine breadcrumbs','panko','panko breadcrumbs'])
add('phyllo','Phyllo','grains','',['phyllo','phyllo dough','phyllo pastry','phyllo sheets','filo','filo pastry'])
add('puff_pastry','Puff Pastry','grains','',['puff pastry'])
add('shortcrust','Shortcrust Pastry','grains','',['shortcrust pastry','pie dough'])
add('pizza_dough','Pizza Dough','grains','',['pizza dough','bread dough'])
add('pav','Pav Buns','grains','',['pav','pav buns','bread rolls','bread roll','rolls','dinner rolls'])
add('couscous','Couscous','grains','',['couscous','israeli couscous','pearl couscous'])
add('bulgur','Bulgur','grains','',['bulgur','bulgur wheat','fine bulgur','fine bulgur wheat','coarse bulgur'])
add('oats','Oats','grains','',['oats','rolled oats','oatmeal','quick oats'])
add('polenta','Polenta','grains','',['polenta','cornmeal','yellow cornmeal'])
add('injera','Injera','grains','',['injera','day-old injera','teff flatbread'])
add('tteok','Rice Cakes','grains','',['tteok','tteok rice cakes','rice cakes','korean rice cakes'])

# ========== PANTRY ==========
add('chickpeas','Chickpeas','pantry','',['chickpeas','canned chickpeas','dried chickpeas','garbanzo beans'])
add('black_beans','Black Beans','pantry','',['black beans','canned black beans','dried black beans','refried black beans'])
add('kidney_beans','Kidney Beans','pantry','',['kidney beans','red kidney beans','canned kidney beans'])
add('white_beans','White Beans','pantry','',['white beans','cannellini beans','navy beans','dried white beans','great northern beans'])
add('pinto_beans','Pinto Beans','pantry','',['pinto beans','refried beans'])
add('fava_beans','Fava Beans','pantry','',['fava beans','dried fava beans','broad beans'])
add('lentils','Lentils','pantry','',['lentils','green lentils','brown lentils','french lentils','puy lentils'])
add('red_lentils','Red Lentils','pantry','',['red lentils','split red lentils','masoor dal'])
add('yellow_split_peas','Yellow Split Peas','pantry','',['yellow split peas','split peas','toor dal','chana dal','moong dal'])

add('chicken_broth','Chicken Broth','pantry','',['chicken broth','chicken stock','chicken or vegetable broth','pork or chicken broth','low-sodium chicken broth'])
add('beef_broth','Beef Broth','pantry','',['beef broth','beef stock'])
add('vegetable_broth','Vegetable Broth','pantry','',['vegetable broth','vegetable stock','veggie broth'])
add('fish_stock','Fish Stock','pantry','',['fish stock','seafood stock'])
add('lamb_stock','Lamb Stock','pantry','',['lamb stock'])
add('dashi','Dashi','pantry','',['dashi','dashi stock','dashi-soy broth'])
add('stock','Stock','pantry','',['stock','broth'])

add('coconut_milk','Coconut Milk','pantry','',['coconut milk','canned coconut milk','full-fat coconut milk','thick coconut milk'])
add('coconut_cream','Coconut Cream','pantry','',['coconut cream'])
add('coconut_water','Coconut Water','pantry','',['coconut water'])
add('coconut_oil','Coconut Oil','pantry','',['coconut oil','virgin coconut oil'])
add('sesame_oil','Sesame Oil','pantry','',['sesame oil','toasted sesame oil','dark sesame oil'])
add('peanut_oil','Peanut Oil','pantry','',['peanut oil','groundnut oil'])
add('mustard_oil','Mustard Oil','pantry','',['mustard oil'])
add('palm_oil','Palm Oil','pantry','',['palm oil','dende oil'])
add('annatto_oil','Annatto Oil','pantry','',['annatto oil','achiote oil'])
add('lard','Lard','pantry','',['lard','rendered lard','lard or vegetable oil'])
add('suet','Suet','pantry','',['suet','beef suet'])

add('pine_nuts','Pine Nuts','pantry','',['pine nuts','pignoli'])
add('walnuts','Walnuts','pantry','',['walnuts','chopped walnuts','walnut halves'])
add('almonds','Almonds','pantry','',['almonds','sliced almonds','slivered almonds','blanched almonds','ground almonds','whole almonds'])
add('pistachios','Pistachios','pantry','',['pistachios','shelled pistachios','chopped pistachios'])
add('peanuts','Peanuts','pantry','',['peanuts','roasted peanuts','crushed peanuts','crushed roasted peanuts','unsalted peanuts'])
add('cashews','Cashews','pantry','',['cashews','roasted cashews','cashew nuts'])
add('sesame_seeds','Sesame Seeds','pantry','',['sesame seeds','toasted sesame seeds','white sesame seeds','black sesame seeds'])
add('candlenuts','Candlenuts','pantry','',['candlenuts'])
add('raisins','Raisins','pantry','',['raisins','golden raisins','sultanas'])
add('currants','Currants','pantry','',['currants','dried currants'])
add('dried_apricots','Dried Apricots','pantry','',['dried apricots'])
add('dates','Dates','pantry','',['dates','medjool dates','pitted dates'])

add('olives','Olives','pantry','',['olives','green olives','black olives','kalamata olives','mixed olives','olives, pitted'])
add('capers','Capers','condiments','',['capers','capers in brine'])
add('gherkins','Gherkins','condiments','',['gherkins','cornichons','gherkin'])
add('grape_leaves','Grape Leaves','pantry','',['grape leaves','grape leaves in brine','vine leaves'])
add('bamboo_shoots','Bamboo Shoots','pantry','',['bamboo shoots','canned bamboo shoots'])
add('do_chua','Pickled Carrots and Daikon','condiments','',['do chua'])
add('nori','Nori','pantry','',['nori','nori sheets','seaweed'])

# ========== CONDIMENTS ==========
add('soy_sauce','Soy Sauce','condiments','',['soy sauce','light soy sauce','dark soy sauce','low-sodium soy sauce','shoyu','japanese soy sauce'])
add('fish_sauce','Fish Sauce','condiments','',['fish sauce','nam pla','nuoc mam','mam nem fermented fish sauce'])
add('oyster_sauce','Oyster Sauce','condiments','',['oyster sauce'])
add('hoisin_sauce','Hoisin Sauce','condiments','',['hoisin sauce','hoisin'])
add('kecap_manis','Kecap Manis','condiments','',['kecap manis','sweet soy sauce','indonesian sweet soy sauce'])
add('worcestershire','Worcestershire Sauce','condiments','',['worcestershire sauce','worcestershire'])
add('ketchup','Ketchup','condiments','',['ketchup','tomato ketchup'])
add('mayonnaise','Mayonnaise','condiments','',['mayonnaise','mayo','japanese mayonnaise','kewpie mayo'])
add('mustard','Mustard','condiments','',['mustard','yellow mustard','dijon mustard','english mustard','whole grain mustard','wholegrain mustard'])
add('honey','Honey','condiments','',['honey','raw honey'])
add('maple_syrup','Maple Syrup','condiments','',['maple syrup','pure maple syrup'])
add('golden_syrup','Golden Syrup','condiments','',['golden syrup','light treacle'])
add('molasses','Molasses','condiments','',['molasses','dark molasses'])
add('pomegranate_molasses','Pomegranate Molasses','condiments','',['pomegranate molasses'])

add('rice_vinegar','Rice Vinegar','condiments','',['rice vinegar','rice wine vinegar'])
add('white_vinegar','White Vinegar','condiments','',['white vinegar','distilled vinegar'])
add('red_wine_vinegar','Red Wine Vinegar','condiments','',['red wine vinegar'])
add('white_wine_vinegar','White Wine Vinegar','condiments','',['white wine vinegar'])
add('apple_cider_vinegar','Apple Cider Vinegar','condiments','',['apple cider vinegar','cider vinegar'])
add('sherry_vinegar','Sherry Vinegar','condiments','',['sherry vinegar'])
add('balsamic_vinegar','Balsamic Vinegar','condiments','',['balsamic vinegar','balsamic'])
add('vinegar','Vinegar','condiments','',['vinegar','malt vinegar'])

add('mirin','Mirin','condiments','',['mirin','sweet rice wine'])
add('sake','Sake','condiments','',['sake','cooking sake'])
add('shaoxing','Shaoxing Wine','condiments','',['shaoxing wine','shaoxing','chinese cooking wine','rice wine'])
add('white_wine','White Wine','pantry','',['white wine','dry white wine'])
add('red_wine','Red Wine','pantry','',['red wine','dry red wine'])
add('sherry','Sherry','pantry','',['sherry','dry sherry'])
add('beer','Beer','pantry','',['beer','dark beer','lager','stout'])

add('gochujang','Gochujang','condiments','',['gochujang','korean chili paste','korean red pepper paste'])
add('gochugaru','Gochugaru','spices','',['gochugaru','korean red pepper flakes','korean chili flakes'])
add('doubanjiang','Doubanjiang','condiments','',['doubanjiang','broad bean chili paste','sichuan chili bean paste'])
add('black_bean_paste','Black Bean Paste','condiments','',['black bean paste','fermented black beans','doenjang'])
add('red_curry_paste','Red Curry Paste','condiments','',['red curry paste'])
add('green_curry_paste','Green Curry Paste','condiments','',['green curry paste'])
add('yellow_curry_paste','Yellow Curry Paste','condiments','',['yellow curry paste'])
add('massaman_curry_paste','Massaman Curry Paste','condiments','',['massaman curry paste'])
add('aji_amarillo_paste','Aji Amarillo Paste','condiments','',['aji amarillo paste','aji amarillo'])
add('aji_panca_paste','Aji Panca Paste','condiments','',['aji panca paste'])
add('aji_limo','Aji Limo','produce','',['aji limo','aji limo chili'])
add('achiote','Achiote Paste','condiments','',['achiote paste','achiote','annatto paste'])
add('chipotle_adobo','Chipotle in Adobo','condiments','',['chipotle in adobo','in adobo','chipotles in adobo','adobo sauce'])
add('pepper_paste','Pepper Paste','condiments','',['pepper paste','turkish pepper paste','biber salcasi'])
add('harissa','Harissa','condiments','',['harissa','harissa paste'])
add('tahini','Tahini','condiments','',['tahini','sesame paste','sesame paste or peanut butter'])
add('peanut_butter','Peanut Butter','condiments','',['peanut butter','natural peanut butter'])
add('caramel_sauce','Caramel Sauce','condiments','',['caramel sauce','caramel'])

# ========== SPICES ==========
add('cumin','Cumin','spices','',['cumin','ground cumin','cumin powder','cumin seeds','whole cumin'])
add('ground_coriander','Coriander (Ground)','spices','',['ground coriander','coriander powder','coriander seeds'])
add('turmeric','Turmeric','spices','',['turmeric','ground turmeric','turmeric powder','fresh turmeric'])
add('paprika','Paprika','spices','',['paprika','sweet paprika','hungarian paprika'])
add('smoked_paprika','Smoked Paprika','spices','',['smoked paprika','sweet smoked paprika','spanish smoked paprika','pimenton'])
add('cinnamon','Cinnamon','spices','',['cinnamon','ground cinnamon','cinnamon powder','cinnamon stick','cinnamon sticks'])
add('nutmeg','Nutmeg','spices','',['nutmeg','ground nutmeg','grated nutmeg','whole nutmeg'])
add('cloves','Cloves','spices','',['cloves','whole cloves','ground cloves'])
add('allspice','Allspice','spices','',['allspice','ground allspice','allspice berries'])
add('cardamom','Cardamom','spices','',['cardamom','ground cardamom','cardamom pods','green cardamom','black cardamom'])
add('star_anise','Star Anise','spices','',['star anise'])
add('anise_seed','Anise Seeds','spices','',['anise seeds','aniseed','anise'])
add('caraway_seed','Caraway Seeds','spices','',['caraway seeds','caraway'])
add('fennel_seed','Fennel Seeds','spices','',['fennel seeds','fennel','ground fennel'])
add('mustard_seed','Mustard Seeds','spices','',['mustard seeds','black mustard seeds','yellow mustard seeds','brown mustard seeds'])
add('fenugreek','Fenugreek','spices','',['fenugreek','fenugreek seeds','ground fenugreek','methi'])
add('sumac','Sumac','spices','',['sumac','ground sumac'])
add('saffron','Saffron','spices','',['saffron','saffron threads','saffron strands'])
add('cayenne','Cayenne Pepper','spices','',['cayenne','cayenne pepper','ground cayenne'])
add('sichuan_pepper','Sichuan Peppercorns','spices','',['sichuan peppercorns','szechuan peppercorns','sichuan pepper'])
add('juniper_berries','Juniper Berries','spices','',['juniper berries'])
add('rose_water','Rose Water','baking','',['rose water','rosewater'])
add('orange_blossom','Orange Blossom Water','baking','',['orange blossom','orange blossom water'])
add('curry_powder','Curry Powder','spices','',['curry powder','mild curry powder','madras curry powder'])
add('garam_masala','Garam Masala','spices','',['garam masala'])
add('tandoori_masala','Tandoori Masala','spices','',['tandoori masala'])
add('five_spice','Five-Spice Powder','spices','',['five-spice powder','five spice','chinese five spice','chinese five-spice'])
add('berbere','Berbere','spices','',['berbere','berbere spice blend','berbere spice'])
add('mitmita','Mitmita','spices','',['mitmita','mitmita spice blend'])
add('ras_el_hanout','Ras el Hanout','spices','',['ras el hanout'])
add('baharat','Baharat','spices','',['baharat','seven-spice mix','seven spice','lebanese seven spice'])
add('zaatar','Zaatar','spices','',['zaatar','za atar'])
add('old_bay','Old Bay','spices','',['old bay','old bay seasoning'])
add('cajun_seasoning','Cajun Seasoning','spices','',['cajun seasoning','cajun spice'])
add('bbq_rub','BBQ Dry Rub','spices','',['bbq dry rub','bbq rub','dry rub'])
add('mixed_spice','Mixed Spice','spices','',['mixed spice','pumpkin spice'])
add('toasted_rice_powder','Toasted Rice Powder','spices','',['toasted rice powder','khao khua'])

# ========== BAKING ==========
add('sugar','Sugar','baking','',['sugar','granulated sugar','white sugar','cane sugar','caster sugar','superfine sugar'])
add('brown_sugar','Brown Sugar','baking','',['brown sugar','light brown sugar','dark brown sugar','muscovado'])
add('powdered_sugar','Powdered Sugar','baking','',['powdered sugar','confectioners sugar','icing sugar'])
add('palm_sugar','Palm Sugar','baking','',['palm sugar','coconut sugar','jaggery','gula melaka'])
add('rock_sugar','Rock Sugar','baking','',['rock sugar','chinese rock sugar'])
add('yeast','Yeast','baking','',['yeast','active dry yeast','instant yeast','dry yeast','fresh yeast'])
add('vanilla','Vanilla','baking','',['vanilla','vanilla extract','vanilla bean','vanilla pod','vanilla paste'])
add('chocolate','Chocolate','baking','',['chocolate','dark chocolate','bittersweet chocolate','semisweet chocolate','mexican chocolate','chocolate chips'])
add('cocoa','Cocoa Powder','baking','',['cocoa powder','cocoa','unsweetened cocoa powder'])
add('graham_crust','Graham Cracker Crust','baking','',['graham cracker crust','graham crackers'])

# ========== FROZEN ==========
add('mixed_vegetables','Mixed Vegetables','frozen','',['mixed vegetables','frozen mixed vegetables'])


# ========== MISC ADDITIONS ==========
add('kimchi','Kimchi','condiments','',['kimchi','aged kimchi','well-fermented kimchi','napa kimchi'])
add('hummus','Hummus','condiments','',['hummus'])
add('tzatziki','Tzatziki','condiments','',['tzatziki'])
add('bechamel','Bechamel Sauce','condiments','',['bechamel','bechamel sauce','white sauce'])
add('chermoula','Chermoula','condiments','',['chermoula'])
add('jam','Jam','condiments','',['jam','raspberry jam','strawberry jam','apricot jam','preserves'])
add('turnip','Turnip','produce','',['turnip','turnips','turnip greens','grelos'])
add('tomatillo','Tomatillo','produce','',['tomatillo','tomatillos'])
add('wasabi','Wasabi','condiments','',['wasabi','wasabi paste'])
add('mace','Mace','spices','',['mace','ground mace'])
add('savory','Savory','spices','',['savory','dried savory'])
add('walnut_oil','Walnut Oil','pantry','',['walnut oil'])
add('argan_oil','Argan Oil','pantry','',['argan oil'])
add('morcilla','Morcilla','proteins','',['morcilla','blood sausage','black pudding'])
add('veal','Veal','proteins','',['veal','veal shanks','veal cutlets','veal scaloppine','ground veal'])
add('venison','Venison','proteins','',['venison','deer meat'])
add('jackfruit','Jackfruit','produce','',['jackfruit','young jackfruit','green jackfruit'])
add('freekeh','Freekeh','grains','',['freekeh','whole freekeh','cracked freekeh'])
add('piloncillo','Piloncillo','baking','',['piloncillo','mexican brown sugar'])
add('guajillo','Guajillo Chile','spices','',['guajillo','guajillo chiles','guajillo chilies','dried guajillo'])
add('ancho','Ancho Chile','spices','',['ancho','ancho chiles','ancho chilies','dried ancho'])
add('poblano','Poblano Pepper','produce','',['poblano','poblano pepper','poblano peppers','poblano chiles'])
add('yam','Yam','produce','',['yam','yams','yellow yam','yamaimo','yamaimo yam'])
add('snail','Snails','proteins','',['snails','river snails','escargot'])
add('whitebait','Whitebait','proteins','',['whitebait'])
add('tocino','Tocino','proteins','',['tocino','salt pork'])
add('maggi','Maggi Seasoning','condiments','',['maggi','maggi seasoning','maggi seasoning sauce'])
add('yuzu_kosho','Yuzu Kosho','condiments','',['yuzu kosho','yuzu'])
add('cocoa_nibs','Cocoa Nibs','baking','',['cocoa nibs','cacao nibs'])
add('gelatin','Gelatin','baking','',['gelatin','gelatine','gelatin sheets','gelatin leaves'])
add('cornflakes','Cornflakes','grains','',['cornflakes','corn flakes'])
add('crepe','Crepe','grains','',['crepes','thin crepes','crepe'])
add('tempura','Tempura Batter','grains','',['tempura','tempura batter','tempura batter mix','tempura flour'])
add('tostada','Tostada','grains','',['tostada','tostadas'])
add('lavash','Lavash','grains','',['lavash','lavash breads','lavash bread'])
add('beetroot','Beetroot','produce','',['beetroot','beet','beets','pickled beetroot'])
add('shiro','Shiro Powder','pantry','',['shiro powder','roasted chickpea flour'])
add('vatapa','Vatapa','condiments','',['vatapa'])
add('browning_sauce','Browning Sauce','condiments','',['browning sauce','gravy browning'])
add('bouquet_garni','Bouquet Garni','spices','',['bouquet garni','garni','herbs bundle'])

# ========== COVERAGE TEST + WRITE ==========
raw_names = Counter()
for r in json.load(open(RECIPES)):
    for ing in r.get('ingredients', []):
        n = ing.get('name','').strip().lower()
        if n: raw_names[n]+=1

alias_index = {}
for c in C:
    for a in c['aliases']:
        alias_index[a] = c['id']

token_index = {}
for c in C:
    for a in c['aliases']:
        parts = a.split()
        if parts:
            w = parts[-1]
            if len(w) > 3 and w not in token_index:
                token_index[w] = c['id']

ADJ_RE = re.compile(r'^(canned|fresh|dried|ground|chopped|sliced|diced|grated|minced|crushed|peeled|cooked|raw|whole|large|small|medium|ripe|toasted|roasted|boiled|steamed|fried|mashed|shredded|thinly|finely|coarsely|roughly|frozen)\s+')

def match_raw(raw):
    n = norm_for_match(raw)
    if not n: return None
    if n in STAPLES: return 'STAPLE'
    if n in alias_index: return alias_index[n]
    # strip leading adjectives
    n2 = n
    while True:
        nn = ADJ_RE.sub('', n2)
        if nn == n2: break
        n2 = nn
    if n2 in alias_index: return alias_index[n2]
    # drop prep suffix after comma
    head = n.split(',')[0].strip()
    if head in alias_index: return alias_index[head]
    head2 = head
    while True:
        nn = ADJ_RE.sub('', head2)
        if nn == head2: break
        head2 = nn
    if head2 in alias_index: return alias_index[head2]
    # longest alias substring match (word boundary)
    best = None; best_len = 0
    for alias, cid in alias_index.items():
        if len(alias) < 4: continue
        if re.search(r'(^|[^a-z])'+re.escape(alias)+r'([^a-z]|$)', n):
            if len(alias) > best_len:
                best = cid; best_len = len(alias)
    if best: return best
    # last-word token fallback
    for w in reversed(head.split()):
        if w in token_index:
            return token_index[w]
    return None

matched_occ = 0
matched_uniq = 0
unmatched = []
for raw, count in raw_names.items():
    m = match_raw(raw)
    if m:
        matched_occ += count
        matched_uniq += 1
    else:
        unmatched.append((count, raw))

total_occ = sum(raw_names.values())
total_uniq = len(raw_names)
print(f'Canonicals: {len(C)}')
print(f'Total aliases: {sum(len(c["aliases"]) for c in C)}')
print(f'Occurrences: {matched_occ}/{total_occ} = {100*matched_occ/total_occ:.1f}%')
print(f'Unique strings: {matched_uniq}/{total_uniq} = {100*matched_uniq/total_uniq:.1f}%')
print()
unmatched.sort(reverse=True)
print('=== TOP 40 UNMATCHED ===')
for count, raw in unmatched[:40]:
    print(count, '|', raw)

out = {'version': 1, 'ingredients': C}
with open(OUT, 'w') as f:
    json.dump(out, f, indent=2, ensure_ascii=False)
print(f'\nWrote {OUT}')
