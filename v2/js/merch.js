/* ==========================================================================
   HOT KOUCHIES MERCH  ·  Edit this file to change the Merch section.
   ==========================================================================

   Clicking an item opens its page in our Printify store. Sizes, colors, cart,
   payment and shipping all happen there. Nothing is sold on this website.

   STORE_URL   Where the "Shop All Merch" button goes.
   SHOW        How many items to show on the page. The button covers the rest.
   SHUFFLE     true  = a random pick from the whole list on every page load.
               false = always the first ones in the list, in order.

   TO ADD AN ITEM
     1. Publish it in Printify, then open its page in the store.
     2. Copy any block below, paste it where you want it in the order, and fill it in.

   FIELDS
     name       What customers see here. Can be shorter than the Printify title.
     price      Must match the Printify store. Prices do NOT update by themselves.
     link       The item's page: STORE + "/product/" + the number in its address.
     photo      The Printify photo address (right-click the photo > Copy image address),
                or the name of a file in v2/assets/merch/ WITHOUT ".jpg".
     available  true = show it, false = hide it.
   ========================================================================== */

const STORE = "https://hot-kouchies.printify.me";
const PHOTOS = "https://images-api.printify.com/mockup";

window.MERCH_STORE_URL = STORE + "/products";
window.MERCH_SHOW = 8;
window.MERCH_SHUFFLE = true;

window.MERCH = [
  {
    name: "Everyone Loves a Hot Kouchie Tee",
    price: "28",
    link: STORE + "/product/33308724",
    photo: PHOTOS + "/6ad6793374b824c653063f8f/105277/97992/everyone-loves-a-hot-kouchie-t-shirt.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Hot Buns Club Trucker Hat",
    price: "26",
    link: STORE + "/product/33309140",
    photo: PHOTOS + "/6ad67c13f9f5121b6706d12f/116761/112812/hot-buns-club-trucker-hat-peach-retro-snapback-cap.jpg?camera_label=front",
    available: true,
  },
  {
    name: "When the O Is in Dough Hoodie",
    price: "38",
    link: STORE + "/product/33687852",
    photo: PHOTOS + "/6ae367e96f397b07a204cf6c/32912/98425/when-the-o-is-in-dough-hot-kouchies-hoodie.jpg?camera_label=back",
    available: true,
  },
  {
    name: "Bad Influence Tee",
    price: "28",
    link: STORE + "/product/33275146",
    photo: PHOTOS + "/6ad558c5a11196e1a802dd27/38662/102044/bad-influence-hot-kouchies-graphic-tee.jpg?camera_label=front-2",
    available: true,
  },
  {
    name: "Hot Kouchies Racerback Tank",
    price: "22.50",
    link: STORE + "/product/34257402",
    photo: PHOTOS + "/6af3e9ba2143278ba00ad38b/25941/111806/hot-kouchies-racerback-tank.jpg?camera_label=front-2",
    available: true,
  },
  {
    name: "Portland, Oregon Trucker Cap",
    price: "28",
    link: STORE + "/product/33277384",
    photo: PHOTOS + "/6ad5658f7e86416ffc09d007/118723/110130/hot-kouchies-portland-oregon-trucker-cap.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Portland Stuffed Camp Cup",
    price: "22",
    link: STORE + "/product/33304497",
    photo: PHOTOS + "/6ad662fa7d6e00db45079059/87867/54372/portland-stuffed-hot-kouchies-enamel-camp-cup.jpg?camera_label=left",
    available: true,
  },
  {
    name: "Respect Your Local Kouchie Sticker",
    price: "5",
    link: STORE + "/product/33305876",
    photo: PHOTOS + "/6ad6699a271c4145b5006308/45750/16655/respect-your-local-kouchie-portland-pride-kiss-cut-sticker.jpg?camera_label=front",
    available: true,
  },

  {
    name: "Respect Your Local Kouchie Tee",
    price: "28",
    link: STORE + "/product/33276892",
    photo: PHOTOS + "/6ad560424fb86bf4c7084203/64768/97992/respect-your-local-kouchie-t-shirt.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Hot Kouchies Tee",
    price: "28",
    link: STORE + "/product/33276751",
    photo: PHOTOS + "/6ad560e8a11196e1a802e6b8/68770/97992/hot-kouchies-t-shirt.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Portland Likes Stuff Tee",
    price: "28",
    link: STORE + "/product/33304299",
    photo: PHOTOS + "/6ad661361cc8cbc9ce094b6d/64943/103295/portland-likes-stuff-retro-oregon-graphic-t-shirt.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Women's Washed Mesh-Back Cap",
    price: "29",
    link: STORE + "/product/33341888",
    photo: PHOTOS + "/6ad792b7cfe9581c8b06673c/122991/135019/womens-washed-mesh-back-cap.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Everyone Loves a Hot Kouchie Camp Cup",
    price: "22",
    link: STORE + "/product/33277572",
    photo: PHOTOS + "/6ad568e24fb86bf4c70849d7/87867/54372/everyone-loves-a-hot-kouchie-enamel-camp-cup.jpg?camera_label=left",
    available: true,
  },
  {
    name: "Peach Camping Mug",
    price: "22",
    link: STORE + "/product/33304066",
    photo: PHOTOS + "/6ad65f9cdc00409e690763ad/70768/6897/hot-kouches-peach-enamel-camping-mug.jpg?camera_label=right",
    available: true,
  },
  {
    name: "Everyone Loves a Hot Kouchie Sticker",
    price: "5",
    link: STORE + "/product/33306353",
    photo: PHOTOS + "/6ad66d943c2fe90c6102ee43/45750/16655/everyone-loves-a-hot-kouchie-kiss-cut-sticker.jpg?camera_label=front",
    available: true,
  },
  {
    name: "Portland Likes It Stuffed Sticker",
    price: "5",
    link: STORE + "/product/33304796",
    photo: PHOTOS + "/6ad664957ad6260fb802598c/45750/16655/portland-likes-it-stuffed-kiss-cut-sticker.jpg?camera_label=front",
    available: true,
  },
];
