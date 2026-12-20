/* ==========================================================================
   HOT KOUCHIES MENU  ·  This is the only file you need to edit to change the menu.
   ==========================================================================

   Each Kouchie is one block between { and }. The page builds the menu from
   this list, in this order.

   TO ADD A KOUCHIE
     1. Copy the TEMPLATE block at the bottom, paste it into the list, and fill it in.
     2. Save its photo as  v2/assets/menu/<photo>.jpg
        (tools/add-photo.ps1 does this for you from a big PNG. See README.md.)

   TO REMOVE ONE
     - Delete its block, or set  available: false  to hide it for now
       (handy for seasonal or sold-out items; flip it back to true later).

   TO SWAP A PHOTO
     - Replace the file in v2/assets/menu/ using the same name. Nothing else changes.

   FIELDS
     name         What customers see.
     type         "savory" or "sweet". This drives the Savory / Sweet filter buttons.
     description  The cheeky one-liner.
     ingredients  What's actually in it. Shown under the description.
     price        e.g. "4.50". Leave as "" to hide the price.
     photo        File name in v2/assets/menu/ WITHOUT ".jpg".
     badge        Optional little tag like "New", "Seasonal", "Fan Fave". Use "" for none.
     available    true = show it, false = hide it.

   Keep the commas between blocks. Text goes inside "double quotes".
   ========================================================================== */

window.MENU = [
  {
    name: "The Morning After",
    type: "savory",
    description: "Absolutely no regrets.",
    ingredients: "Egg, sausage, cheddar",
    price: "",
    photo: "the-morning-after",
    badge: "",
    available: true,
  },
  {
    name: "Hot & Bothered",
    type: "savory",
    description: "Whatever poor decisions brought you here.",
    ingredients: "Jalapeño, pepper jack",
    price: "",
    photo: "hot-and-bothered",
    badge: "",
    available: true,
  },
  {
    // DRAFT: description + ingredients guessed from the photo. Please confirm.
    name: "Hot Damn & Cheese",
    type: "savory",
    description: "Hot damn, that's a lot of ham.",
    ingredients: "Ham, egg, cheese",
    price: "",
    photo: "hot-damn-and-cheese",
    badge: "New",
    available: true,
  },
  {
    name: "Orange You Naughty",
    type: "sweet",
    description: "Sweet, creamy, inappropriate.",
    ingredients: "Cream cheese, fresh orange zest",
    price: "",
    photo: "orange-you-naughty",
    badge: "",
    available: true,
  },
  {
    name: "Blue Balls",
    type: "sweet",
    description: "Finally, a cure.",
    ingredients: "Oregon blueberries, cream cheese",
    price: "",
    photo: "blue-balls",
    badge: "",
    available: true,
  },
  {
    name: "Sweet Cheeks",
    type: "sweet",
    description: "Because sometimes simple is sexy.",
    ingredients: "Sweet cream cheese, streusel",
    price: "",
    photo: "sweet-cheeks",
    badge: "",
    available: true,
  },

  /* ---- TEMPLATE: copy this block (without the /* and * / lines) ----
  {
    name: "New Kouchie Name",
    type: "sweet",
    description: "Cheeky one-liner here.",
    ingredients: "What's in it",
    price: "",
    photo: "new-kouchie-name",
    badge: "New",
    available: true,
  },
  ---- end template ---- */
];
