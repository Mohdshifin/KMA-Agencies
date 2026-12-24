-- Existing catalogue seed: generated from the checked-in products.json.
-- Blank legacy product codes are assigned stable KMA-<legacy-id> SKUs for price imports.
with legacy_products as (
  select *
  from jsonb_to_recordset($kma_seed$[
  {
    "product_code": "KMA-STOOL-HONDA",
    "product_name": "STOOL HONDA",
    "category": "Stools",
    "brand": null,
    "description": null,
    "price": 434,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-STOOL-MILESTONE",
    "product_name": "STOOL MILESTONE",
    "category": "Stools",
    "brand": null,
    "description": null,
    "price": 468,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-STOOL-SQUARESTONE",
    "product_name": "STOOL SQUARESTONE",
    "category": "Stools",
    "brand": null,
    "description": null,
    "price": 541,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-STOOL-STEPPER",
    "product_name": "STOOL STEPPER",
    "category": "Stools",
    "brand": null,
    "description": null,
    "price": 1061,
    "image_url": "/images/stool-stepper.jpg",
    "featured": true
  },
  {
    "product_code": "KMA-CHAIR-CORPORATE",
    "product_name": "CHAIR CORPORATE",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 850,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CHAIR-MAGIC",
    "product_name": "CHAIR MAGIC",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 1031,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CHAIR-OFFICE",
    "product_name": "CHAIR OFFICE",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 1418,
    "image_url": null,
    "featured": true
  },
  {
    "product_code": "KMA-CHAIR-LIBERTY",
    "product_name": "CHAIR LIBERTY",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 725,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CHAIR-CHINTU",
    "product_name": "CHAIR CHINTU",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 251,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CHAIR-TINU",
    "product_name": "CHAIR TINU",
    "category": "Chairs",
    "brand": null,
    "description": null,
    "price": 327,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-SUNFLOWER-WITH-BASE-PLATE",
    "product_name": "PLANTER SUNFLOWER WITH BASE PLATE",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 398,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-LOTUS-WITH-BASE-PLATE",
    "product_name": "PLANTER LOTUS WITH BASE PLATE",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 300,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-JASMINE-WITH-BASE-PLATE",
    "product_name": "PLANTER JASMINE WITH BASE PLATE",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 205,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-ROSE-WITH-BASE-PLATE",
    "product_name": "PLANTER ROSE WITH BASE PLATE",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 137,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-LILLY-WITH-BASE-PLATE",
    "product_name": "PLANTER LILLY WITH BASE PLATE",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 93,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-AGRICUTURAL-SPRAYER-RIMZIM",
    "product_name": "AGRICUTURAL SPRAYER RIMZIM",
    "category": "Agriculture",
    "brand": null,
    "description": null,
    "price": 264,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DUSTBIN-DOPHIN",
    "product_name": "DUSTBIN DOPHIN",
    "category": "Dustbins",
    "brand": null,
    "description": null,
    "price": 328,
    "image_url": "/images/dustbin-dophin.webp",
    "featured": false
  },
  {
    "product_code": "KMA-DUSTBIN-ECO-10-WITH-LID",
    "product_name": "DUSTBIN ECO 10 WITH LID",
    "category": "Dustbins",
    "brand": null,
    "description": null,
    "price": 235,
    "image_url": "/images/dustbin-eco-10-with-lid.webp",
    "featured": false
  },
  {
    "product_code": "KMA-DUSTBIN-FROGGY",
    "product_name": "DUSTBIN FROGGY",
    "category": "Dustbins",
    "brand": null,
    "description": null,
    "price": 235,
    "image_url": "/images/dustbin-froggy.webp",
    "featured": false
  },
  {
    "product_code": "KMA-DUSTBIN-INOX-60",
    "product_name": "DUSTBIN INOX 60",
    "category": "Dustbins",
    "brand": null,
    "description": null,
    "price": 895,
    "image_url": null,
    "featured": true
  },
  {
    "product_code": "KMA-SUPLI-ANEE",
    "product_name": "SUPLI ANEE",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 88,
    "image_url": "/images/supli-anee.webp",
    "featured": false
  },
  {
    "product_code": "KMA-SUPLI-LEAF",
    "product_name": "SUPLI LEAF",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 62,
    "image_url": "/images/supli-leaf.jpeg",
    "featured": false
  },
  {
    "product_code": "KMA-SUPLI-ALL-CLEAN",
    "product_name": "SUPLI ALL CLEAN",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 77,
    "image_url": "/images/supli-all-clean.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-SUPLI-MISSCLEAN",
    "product_name": "SUPLI MISSCLEAN",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 60,
    "image_url": "/images/supli-missclean.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-TUB-VISHNUPRIYA",
    "product_name": "TUB VISHNUPRIYA",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 513,
    "image_url": "/images/tub-vishnupriya.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-TUB-HARIPRIYA",
    "product_name": "TUB HARIPRIYA",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 404,
    "image_url": "/images/tub-haripriya.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-TUB-25",
    "product_name": "TUB 25",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 371,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TUB-40",
    "product_name": "TUB 40",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 562,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TUB-50",
    "product_name": "TUB 50",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 655,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-MUG-COLONEL",
    "product_name": "MUG COLONEL",
    "category": "Mugs",
    "brand": null,
    "description": null,
    "price": 52,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-MUG-SOLDIER",
    "product_name": "MUG SOLDIER",
    "category": "Mugs",
    "brand": null,
    "description": null,
    "price": 35,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-MUG-MAJOR",
    "product_name": "MUG MAJOR",
    "category": "Mugs",
    "brand": null,
    "description": null,
    "price": 41,
    "image_url": "/images/mug-major.webp",
    "featured": false
  },
  {
    "product_code": "KMA-MUG-CAPTAIN",
    "product_name": "MUG CAPTAIN",
    "category": "Mugs",
    "brand": null,
    "description": null,
    "price": 55,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-MUG-BRIGADIER",
    "product_name": "MUG BRIGADIER",
    "category": "Mugs",
    "brand": null,
    "description": null,
    "price": 63,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PATLA-PUNCHAM",
    "product_name": "PATLA PUNCHAM",
    "category": "Patla",
    "brand": null,
    "description": null,
    "price": 251,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PATLA-ROUND-MONTY",
    "product_name": "PATLA ROUND MONTY",
    "category": "Patla",
    "brand": null,
    "description": null,
    "price": 273,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PATLA-MAHARAJA",
    "product_name": "PATLA MAHARAJA",
    "category": "Patla",
    "brand": null,
    "description": null,
    "price": 409,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-WILDCAT",
    "product_name": "BUCKET WILDCAT",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 251,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-ECO-FRESH",
    "product_name": "BUCKET ECO FRESH",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 426,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-CEAT",
    "product_name": "BUCKET CEAT",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 518,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-BUTTER-FLY",
    "product_name": "BUCKET BUTTER FLY",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 331,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-NEW-ROCKET",
    "product_name": "BUCKET NEW ROCKET",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 371,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-16",
    "product_name": "BUCKET 16",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 254,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BUCKET-20",
    "product_name": "BUCKET 20",
    "category": "Buckets",
    "brand": null,
    "description": null,
    "price": 336,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SUPLI-BHAGYALAXMI",
    "product_name": "SUPLI BHAGYALAXMI",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 186,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SUPLI-DHANYALAXMI",
    "product_name": "SUPLI DHANYALAXMI",
    "category": "Supli",
    "brand": null,
    "description": null,
    "price": 229,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-RACK-MULTI",
    "product_name": "RACK MULTI",
    "category": "Racks",
    "brand": null,
    "description": null,
    "price": 1263,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-VEGETABLE-RACK-SQUARE",
    "product_name": "VEGETABLE RACK SQUARE",
    "category": "Racks",
    "brand": null,
    "description": null,
    "price": 511,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-VEGETABLE-RACK-ROUND",
    "product_name": "VEGETABLE RACK ROUND",
    "category": "Racks",
    "brand": null,
    "description": null,
    "price": 480,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SAMRUDDHI-CYLINDER-TROLLEY",
    "product_name": "SAMRUDDHI CYLINDER TROLLEY",
    "category": "Trolleys",
    "brand": null,
    "description": null,
    "price": 218,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-JUG-GLAMOUR",
    "product_name": "JUG GLAMOUR",
    "category": "Jugs",
    "brand": null,
    "description": null,
    "price": 126,
    "image_url": "/images/jug-glamour.webp",
    "featured": false
  },
  {
    "product_code": "KMA-JUG-VENUS",
    "product_name": "JUG VENUS",
    "category": "Jugs",
    "brand": null,
    "description": null,
    "price": 132,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BASKET-GULSHAN",
    "product_name": "BASKET GULSHAN",
    "category": "Baskets",
    "brand": null,
    "description": null,
    "price": 537,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BOWL-JERRY",
    "product_name": "BOWL JERRY",
    "category": "Bowls",
    "brand": null,
    "description": null,
    "price": 68,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-BOWL-TOM",
    "product_name": "BOWL TOM",
    "category": "Bowls",
    "brand": null,
    "description": null,
    "price": 98,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-COLANDER",
    "product_name": "COLANDER",
    "category": "Colanders",
    "brand": null,
    "description": null,
    "price": 137,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TRAY-SILK",
    "product_name": "TRAY SILK",
    "category": "Trays",
    "brand": null,
    "description": null,
    "price": 93,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TRAY-ECO",
    "product_name": "TRAY ECO",
    "category": "Trays",
    "brand": null,
    "description": null,
    "price": 156,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TUB-JOLLY",
    "product_name": "TUB JOLLY",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 380,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CRATE-KITCHEN",
    "product_name": "CRATE KITCHEN",
    "category": "Crates",
    "brand": null,
    "description": null,
    "price": 493,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TRAY-222",
    "product_name": "TRAY 222",
    "category": "Trays",
    "brand": null,
    "description": null,
    "price": 207,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TRAY-444",
    "product_name": "TRAY 444",
    "category": "Trays",
    "brand": null,
    "description": null,
    "price": 387,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-AGRICULTURAL-HYDROPHONIC-TRAY-BIG",
    "product_name": "AGRICULTURAL HYDROPHONIC TRAY BIG",
    "category": "Agriculture",
    "brand": null,
    "description": null,
    "price": 227,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-AGRICULTURAL-HYDROPHONIC-TRAY-MINI",
    "product_name": "AGRICULTURAL HYDROPHONIC TRAY MINI",
    "category": "Agriculture",
    "brand": null,
    "description": null,
    "price": 191,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-AGRICULTURAL-SPRAYER-NILGIR-10-LTR",
    "product_name": "AGRICULTURAL SPRAYER NILGIR 10 LTR",
    "category": "Agriculture",
    "brand": null,
    "description": null,
    "price": 382,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-BRAMHAND-PLUS-40-LTR",
    "product_name": "CAN DOODH BRAMHAND PLUS 40 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 1578,
    "image_url": "/images/can-doodh-bramhand-plus-40-ltr.webp",
    "featured": true
  },
  {
    "product_code": "KMA-CAN-DOODH-GANGA-05-LTR",
    "product_name": "CAN DOODH GANGA 05 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 258,
    "image_url": "/images/can-doodh-ganga-05-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-MILKMAID-07-LTR",
    "product_name": "CAN DOODH MILKMAID 07 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 295,
    "image_url": "/images/can-doodh-milkmaid-07-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-PRITHVI-30-LTR",
    "product_name": "CAN DOODH PRITHVI 30 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 1269,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-SAGAR-10-LTR",
    "product_name": "CAN DOODH SAGAR 10 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 432,
    "image_url": "/images/can-doodh-sagar-10-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-SANGAM-15-LTR",
    "product_name": "CAN DOODH SANGAM 15 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 516,
    "image_url": "/images/can-doodh-sangam-15-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-CAN-DOODH-VASUNDHARA-20-LTR",
    "product_name": "CAN DOODH VASUNDHARA 20 LTR",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 833,
    "image_url": "/images/can-doodh-vasundhara-20-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-CAP-MILK-CAN",
    "product_name": "CAP MILK CAN",
    "category": "Milk Cans",
    "brand": null,
    "description": null,
    "price": 30,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DRUM-AIRAVAT-WITH-LID-34-LTR",
    "product_name": "DRUM AIRAVAT WITH LID 34 LTR",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 539,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DRUM-APPU-30-LTR",
    "product_name": "DRUM APPU 30 LTR",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 545,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DRUM-GAJARAJ-WITH-LID-100-LTR",
    "product_name": "DRUM GAJARAJ WITH LID 100 LTR",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 1348,
    "image_url": "/images/drum-gajaraj-with-lid-100-ltr.jpg",
    "featured": true
  },
  {
    "product_code": "KMA-DRUM-JUMBO-PLUS-WITH-LID-22-LTR",
    "product_name": "DRUM JUMBO PLUS WITH LID 22 LTR",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 385,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DRUM-SAMRT-WITH-LID",
    "product_name": "DRUM SAMRT WITH LID",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 1227,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-DRUM-VIRAT-WITH-LID-60-LTR",
    "product_name": "DRUM VIRAT WITH LID 60 LTR",
    "category": "Drums",
    "brand": null,
    "description": null,
    "price": 951,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GARDEN-PIPE-ECO-SANSKRUTI-19MMX15M",
    "product_name": "GARDEN PIPE ECO SANSKRUTI 19MMx15M",
    "category": "Garden Pipes",
    "brand": null,
    "description": null,
    "price": 576,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GARDEN-PIPE-TRIOFLEX-12MMX30M",
    "product_name": "GARDEN PIPE TRIOFLEX 12MMx30M",
    "category": "Garden Pipes",
    "brand": null,
    "description": null,
    "price": 990,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GARDEN-PIPE-TRIOFLEX-19MMX15M",
    "product_name": "GARDEN PIPE TRIOFLEX 19MMx15M",
    "category": "Garden Pipes",
    "brand": null,
    "description": null,
    "price": 1758,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAGER-GANGA-17-LTR",
    "product_name": "GHAGER GANGA 17 LTR",
    "category": "Ghager",
    "brand": null,
    "description": null,
    "price": 311,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAGER-GANGOTRI-14-LTR",
    "product_name": "GHAGER GANGOTRI 14 LTR",
    "category": "Ghager",
    "brand": null,
    "description": null,
    "price": 321,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAGER-JALAGANGA-10-LTR",
    "product_name": "GHAGER JALAGANGA 10 LTR",
    "category": "Ghager",
    "brand": null,
    "description": null,
    "price": 244,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAGER-SHIVGANGA-17-LTR",
    "product_name": "GHAGER SHIVGANGA 17 LTR",
    "category": "Ghager",
    "brand": null,
    "description": null,
    "price": 337,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-BALAJI-MIX",
    "product_name": "GHAMELA BALAJI MIX",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 536,
    "image_url": "/images/Ghamela-balaji-mix.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-BHAGYSHREE-WITH-HANDLE-COLOR",
    "product_name": "GHAMELA BHAGYSHREE WITH HANDLE COLOR",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 295,
    "image_url": "/images/ghamela-bhagyshree-with-handle-color.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-BHAGYSHREE-WITH-HANDLE-BLACK",
    "product_name": "GHAMELA BHAGYSHREE WITH HANDLE BLACK",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 235,
    "image_url": "/images/ghamela-bhagyshree-with-handle-black.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-BIG-BHAGYASHREE",
    "product_name": "GHAMELA BIG BHAGYASHREE",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 660,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-BRAMHA-60-LTR",
    "product_name": "GHAMELA BRAMHA 60 LTR",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 610,
    "image_url": "/images/ghamela-bramha-60-ltr.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-COCO",
    "product_name": "GHAMELA COCO",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 681,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-CONSTRO-PLUS",
    "product_name": "GHAMELA CONSTRO PLUS",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 144,
    "image_url": "/images/ghamela-constro-plus.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-COTTON-ORANGE",
    "product_name": "GHAMELA COTTON ORANGE",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 1260,
    "image_url": "/images/ghamela-cotton-orange.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-FRUIT",
    "product_name": "GHAMELA FRUIT",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 138,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-KARTIK",
    "product_name": "GHAMELA KARTIK",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 355,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-KISSAN",
    "product_name": "GHAMELA KISSAN",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 153,
    "image_url": "/images/ghamela-kissan.jpg",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-M-MINI-CONSTRO-MIX",
    "product_name": "GHAMELA M MINI CONSTRO MIX",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 117,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-MASTYRAJ",
    "product_name": "GHAMELA MASTYRAJ",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 438,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-MASTYARANI",
    "product_name": "GHAMELA MASTYARANI",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 292,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-MULTIPURPOSE-SUPER",
    "product_name": "GHAMELA MULTIPURPOSE SUPER",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 215,
    "image_url": "/images/ghamela-multipurpose-super.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-NEW-CONTRO-MIX",
    "product_name": "GHAMELA NEW CONTRO+ MIX",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 90,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-PADMAPRIYA",
    "product_name": "GHAMELA PADMAPRIYA",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 522,
    "image_url": "/images/ghamela-padmapriya.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-PADMAVATI",
    "product_name": "GHAMELA PADMAVATI",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 221,
    "image_url": "/images/ghamela-padmavati.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-POWER",
    "product_name": "GHAMELA POWER",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 145,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-RAJRAJESWARI-530-MIX",
    "product_name": "GHAMELA RAJRAJESWARI 530 MIX",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 171,
    "image_url": "/images/ghamela-rajrajeswari-530-mix.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-RUDHRALAKSHMI",
    "product_name": "GHAMELA RUDHRALAKSHMI",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 489,
    "image_url": "/images/ghamela-rudhralakshmi.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-SATYAPREM",
    "product_name": "GHAMELA SATYAPREM",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 296,
    "image_url": "/images/ghamela-satyaprem.webp",
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-SHAHEEN-WITH-PH-HANDLE",
    "product_name": "GHAMELA SHAHEEN WITH PH HANDLE",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 1221,
    "image_url": "/images/ghamela-shaheen-with-ph-handle.webp",
    "featured": true
  },
  {
    "product_code": "KMA-GHAMELA-TOOFAN",
    "product_name": "GHAMELA TOOFAN",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 237,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-GHAMELA-YASHOLAXMI",
    "product_name": "GHAMELA YASHOLAXMI",
    "category": "Ghamela",
    "brand": null,
    "description": null,
    "price": 259,
    "image_url": "/images/ghamela-yasholaxmi.webp",
    "featured": false
  },
  {
    "product_code": "KMA-JOINTER-12-CRATE",
    "product_name": "JOINTER 12 CRATE",
    "category": "Jointers",
    "brand": null,
    "description": null,
    "price": 7,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-JOINTER-19-CRATE",
    "product_name": "JOINTER 19 CRATE",
    "category": "Jointers",
    "brand": null,
    "description": null,
    "price": 8,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-JOINTER-25-CRATE",
    "product_name": "JOINTER 25 CRATE",
    "category": "Jointers",
    "brand": null,
    "description": null,
    "price": 10,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-LOTA-AKBARI-MIX",
    "product_name": "LOTA AKBARI MIX",
    "category": "Lota",
    "brand": null,
    "description": null,
    "price": 83,
    "image_url": "/images/lota-akbari-mix.webp",
    "featured": false
  },
  {
    "product_code": "KMA-LOTA-NEW-TAJ",
    "product_name": "LOTA NEW TAJ",
    "category": "Lota",
    "brand": null,
    "description": null,
    "price": 98,
    "image_url": "/images/lota-new-taj.webp",
    "featured": false
  },
  {
    "product_code": "KMA-PHAWARA-13",
    "product_name": "PHAWARA 13",
    "category": "Phawara",
    "brand": null,
    "description": null,
    "price": 169,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PHAWARA-HANDLE",
    "product_name": "PHAWARA HANDLE",
    "category": "Phawara",
    "brand": null,
    "description": null,
    "price": 181,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-JASMINE-WITH-BASE-PLATE-12",
    "product_name": "PLANTER JASMINE WITH BASE PLATE 12\"",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 246,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-LILLY-WITH-BASE-PLATE-8",
    "product_name": "PLANTER LILLY WITH BASE PLATE 8\"",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 126,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-LOTUS-WITH-BASE-PLATE-14",
    "product_name": "PLANTER LOTUS WITH BASE PLATE 14\"",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 364,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-ROSE-WITH-BASE-PLATE-10",
    "product_name": "PLANTER ROSE WITH BASE PLATE 10\"",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 172,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-SUNFLOWER-WITH-BASE-PLATE-16",
    "product_name": "PLANTER SUNFLOWER WITH BASE PLATE 16\"",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 467,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-SQUARE-10",
    "product_name": "PLANTER SQUARE 10",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 139,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-SQUARE-12",
    "product_name": "PLANTER SQUARE 12",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 203,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-PLANTER-SQUARE-14",
    "product_name": "PLANTER SQUARE 14",
    "category": "Planters",
    "brand": null,
    "description": null,
    "price": 308,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SHERPA-HANDLE-1-MTR",
    "product_name": "SHERPA HANDLE 1 MTR",
    "category": "Sherpa",
    "brand": null,
    "description": null,
    "price": 165,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SHERPA-RED",
    "product_name": "SHERPA RED",
    "category": "Sherpa",
    "brand": null,
    "description": null,
    "price": 236,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-SHOWEL-WITH-HANDLE-RED",
    "product_name": "SHOWEL WITH HANDLE RED",
    "category": "Shovels",
    "brand": null,
    "description": null,
    "price": 484,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TARPAULIN-SAMRUDDHI-120-GSM-12X18",
    "product_name": "TARPAULIN SAMRUDDHI 120 GSM 12x18",
    "category": "Tarpaulins",
    "brand": null,
    "description": null,
    "price": 714,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TARPAULIN-SAMRUDDHI-120-GSM-15X15",
    "product_name": "TARPAULIN SAMRUDDHI 120 GSM 15X15",
    "category": "Tarpaulins",
    "brand": null,
    "description": null,
    "price": 742,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TARPAULIN-SAMRUDDHI-120-GSM-09X12",
    "product_name": "TARPAULIN SAMRUDDHI 120 GSM 09X12",
    "category": "Tarpaulins",
    "brand": null,
    "description": null,
    "price": 368,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TARPAULIN-SAMRUDDHI-120-GSM-09X06",
    "product_name": "TARPAULIN SAMRUDDHI 120 GSM 09x06",
    "category": "Tarpaulins",
    "brand": null,
    "description": null,
    "price": 193,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TUB-MATSYAGANDHA-NET",
    "product_name": "TUB MATSYAGANDHA NET",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 301,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-TUB-MATSYAGANDHA-PLUS-NET",
    "product_name": "TUB MATSYAGANDHA PLUS NET",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 306,
    "image_url": "/images/tub-matsyagandha-plus-net.webp",
    "featured": false
  },
  {
    "product_code": "KMA-TUB-MINI-MATSYAGANDHA",
    "product_name": "TUB MINI MATSYAGANDHA",
    "category": "Tubs",
    "brand": null,
    "description": null,
    "price": 210,
    "image_url": "/images/tub-mini-matsyagandha.webp",
    "featured": false
  },
  {
    "product_code": "KMA-LAPETA-3-X150-MILKY-WHITE",
    "product_name": "LAPETA 3\"x150 MILKY WHITE",
    "category": "Lapeta",
    "brand": null,
    "description": null,
    "price": 4443,
    "image_url": null,
    "featured": false
  },
  {
    "product_code": "KMA-LAPETA-4-X60-MILKY-WHITE",
    "product_name": "LAPETA 4\"x60 MILKY WHITE",
    "category": "Lapeta",
    "brand": null,
    "description": null,
    "price": 2269,
    "image_url": null,
    "featured": false
  }
]$kma_seed$::jsonb) as row_data(
    product_code text,
    product_name text,
    category text,
    brand text,
    description text,
    price numeric,
    image_url text,
    featured boolean
  )
)
insert into public.products (
  product_code, product_name, category, brand, description, price, image_url, featured
)
select product_code, product_name, category, brand, description, price, image_url, featured
from legacy_products
on conflict do nothing;
