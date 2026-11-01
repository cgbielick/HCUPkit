# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2018_DX_PR_GRPS.ASC",
  col_positions = fwf_positions(
    start = c(1, 6, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 316, 317, 318, 319, 320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 369, 370, 371, 372, 373, 374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 389, 390, 391, 392, 393, 394, 395, 396, 397, 398, 399, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 425, 426, 427, 428, 429, 430, 431, 432, 433, 434, 435, 436, 437, 438, 439, 440, 441, 442, 443, 444, 445, 446, 447, 448, 449, 450, 451, 452, 453, 454, 455, 456, 457, 458, 459, 460, 461, 462, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478, 479, 480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493, 494, 495, 496, 497, 498, 499, 500, 501, 502, 503, 504, 505, 506, 507, 508, 509, 510, 511, 512, 513, 514, 515, 516, 517, 518, 519, 520, 521, 522, 523, 524, 525, 526, 527, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538, 539, 540, 541, 542, 543, 544, 545, 546, 547, 548, 549, 550, 551, 552, 553, 554, 555, 556, 562),
    end = c(5, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 316, 317, 318, 319, 320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 369, 370, 371, 372, 373, 374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 389, 390, 391, 392, 393, 394, 395, 396, 397, 398, 399, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 425, 426, 427, 428, 429, 430, 431, 432, 433, 434, 435, 436, 437, 438, 439, 440, 441, 442, 443, 444, 445, 446, 447, 448, 449, 450, 451, 452, 453, 454, 455, 456, 457, 458, 459, 460, 461, 462, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478, 479, 480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493, 494, 495, 496, 497, 498, 499, 500, 501, 502, 503, 504, 505, 506, 507, 508, 509, 510, 511, 512, 513, 514, 515, 516, 517, 518, 519, 520, 521, 522, 523, 524, 525, 526, 527, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538, 539, 540, 541, 542, 543, 544, 545, 546, 547, 548, 549, 550, 551, 552, 553, 554, 555, 561, 567),
    col_names = c("HOSP_NIS", "KEY_NIS", "DXCCSR_BLD001", "DXCCSR_BLD002", "DXCCSR_BLD003", "DXCCSR_BLD004", "DXCCSR_BLD005", "DXCCSR_BLD006", "DXCCSR_BLD007", "DXCCSR_BLD008", "DXCCSR_BLD009", "DXCCSR_BLD010", "DXCCSR_CIR001", "DXCCSR_CIR002", "DXCCSR_CIR003", "DXCCSR_CIR004", "DXCCSR_CIR005", "DXCCSR_CIR006", "DXCCSR_CIR007", "DXCCSR_CIR008", "DXCCSR_CIR009", "DXCCSR_CIR010", "DXCCSR_CIR011", "DXCCSR_CIR012", "DXCCSR_CIR013", "DXCCSR_CIR014", "DXCCSR_CIR015", "DXCCSR_CIR016", "DXCCSR_CIR017", "DXCCSR_CIR018", "DXCCSR_CIR019", "DXCCSR_CIR020", "DXCCSR_CIR021", "DXCCSR_CIR022", "DXCCSR_CIR023", "DXCCSR_CIR024", "DXCCSR_CIR025", "DXCCSR_CIR026", "DXCCSR_CIR027", "DXCCSR_CIR028", "DXCCSR_CIR029", "DXCCSR_CIR030", "DXCCSR_CIR031", "DXCCSR_CIR032", "DXCCSR_CIR033", "DXCCSR_CIR034", "DXCCSR_CIR035", "DXCCSR_CIR036", "DXCCSR_CIR037", "DXCCSR_CIR038", "DXCCSR_CIR039", "DXCCSR_DIG001", "DXCCSR_DIG002", "DXCCSR_DIG003", "DXCCSR_DIG004", "DXCCSR_DIG005", "DXCCSR_DIG006", "DXCCSR_DIG007", "DXCCSR_DIG008", "DXCCSR_DIG009", "DXCCSR_DIG010", "DXCCSR_DIG011", "DXCCSR_DIG012", "DXCCSR_DIG013", "DXCCSR_DIG014", "DXCCSR_DIG015", "DXCCSR_DIG016", "DXCCSR_DIG017", "DXCCSR_DIG018", "DXCCSR_DIG019", "DXCCSR_DIG020", "DXCCSR_DIG021", "DXCCSR_DIG022", "DXCCSR_DIG023", "DXCCSR_DIG024", "DXCCSR_DIG025", "DXCCSR_EAR001", "DXCCSR_EAR002", "DXCCSR_EAR003", "DXCCSR_EAR004", "DXCCSR_EAR005", "DXCCSR_EAR006", "DXCCSR_END001", "DXCCSR_END002", "DXCCSR_END003", "DXCCSR_END004", "DXCCSR_END005", "DXCCSR_END006", "DXCCSR_END007", "DXCCSR_END008", "DXCCSR_END009", "DXCCSR_END010", "DXCCSR_END011", "DXCCSR_END012", "DXCCSR_END013", "DXCCSR_END014", "DXCCSR_END015", "DXCCSR_END016", "DXCCSR_END017", "DXCCSR_EXT001", "DXCCSR_EXT002", "DXCCSR_EXT003", "DXCCSR_EXT004", "DXCCSR_EXT005", "DXCCSR_EXT006", "DXCCSR_EXT007", "DXCCSR_EXT008", "DXCCSR_EXT009", "DXCCSR_EXT010", "DXCCSR_EXT011", "DXCCSR_EXT012", "DXCCSR_EXT013", "DXCCSR_EXT014", "DXCCSR_EXT015", "DXCCSR_EXT016", "DXCCSR_EXT017", "DXCCSR_EXT018", "DXCCSR_EXT019", "DXCCSR_EXT020", "DXCCSR_EXT021", "DXCCSR_EXT022", "DXCCSR_EXT023", "DXCCSR_EXT024", "DXCCSR_EXT025", "DXCCSR_EXT026", "DXCCSR_EXT027", "DXCCSR_EXT028", "DXCCSR_EXT029", "DXCCSR_EXT030", "DXCCSR_EYE001", "DXCCSR_EYE002", "DXCCSR_EYE003", "DXCCSR_EYE004", "DXCCSR_EYE005", "DXCCSR_EYE006", "DXCCSR_EYE007", "DXCCSR_EYE008", "DXCCSR_EYE009", "DXCCSR_EYE010", "DXCCSR_EYE011", "DXCCSR_EYE012", "DXCCSR_FAC001", "DXCCSR_FAC002", "DXCCSR_FAC003", "DXCCSR_FAC004", "DXCCSR_FAC005", "DXCCSR_FAC006", "DXCCSR_FAC007", "DXCCSR_FAC008", "DXCCSR_FAC009", "DXCCSR_FAC010", "DXCCSR_FAC011", "DXCCSR_FAC012", "DXCCSR_FAC013", "DXCCSR_FAC014", "DXCCSR_FAC015", "DXCCSR_FAC016", "DXCCSR_FAC017", "DXCCSR_FAC018", "DXCCSR_FAC019", "DXCCSR_FAC020", "DXCCSR_FAC021", "DXCCSR_FAC022", "DXCCSR_FAC023", "DXCCSR_FAC024", "DXCCSR_FAC025", "DXCCSR_GEN001", "DXCCSR_GEN002", "DXCCSR_GEN003", "DXCCSR_GEN004", "DXCCSR_GEN005", "DXCCSR_GEN006", "DXCCSR_GEN007", "DXCCSR_GEN008", "DXCCSR_GEN009", "DXCCSR_GEN010", "DXCCSR_GEN011", "DXCCSR_GEN012", "DXCCSR_GEN013", "DXCCSR_GEN014", "DXCCSR_GEN015", "DXCCSR_GEN016", "DXCCSR_GEN017", "DXCCSR_GEN018", "DXCCSR_GEN019", "DXCCSR_GEN020", "DXCCSR_GEN021", "DXCCSR_GEN022", "DXCCSR_GEN023", "DXCCSR_GEN024", "DXCCSR_GEN025", "DXCCSR_GEN026", "DXCCSR_INF001", "DXCCSR_INF002", "DXCCSR_INF003", "DXCCSR_INF004", "DXCCSR_INF005", "DXCCSR_INF006", "DXCCSR_INF007", "DXCCSR_INF008", "DXCCSR_INF009", "DXCCSR_INF010", "DXCCSR_INF011", "DXCCSR_INF012", "DXCCSR_INJ001", "DXCCSR_INJ002", "DXCCSR_INJ003", "DXCCSR_INJ004", "DXCCSR_INJ005", "DXCCSR_INJ006", "DXCCSR_INJ007", "DXCCSR_INJ008", "DXCCSR_INJ009", "DXCCSR_INJ010", "DXCCSR_INJ011", "DXCCSR_INJ012", "DXCCSR_INJ013", "DXCCSR_INJ014", "DXCCSR_INJ015", "DXCCSR_INJ016", "DXCCSR_INJ017", "DXCCSR_INJ018", "DXCCSR_INJ019", "DXCCSR_INJ020", "DXCCSR_INJ021", "DXCCSR_INJ022", "DXCCSR_INJ023", "DXCCSR_INJ024", "DXCCSR_INJ025", "DXCCSR_INJ026", "DXCCSR_INJ027", "DXCCSR_INJ028", "DXCCSR_INJ029", "DXCCSR_INJ030", "DXCCSR_INJ031", "DXCCSR_INJ032", "DXCCSR_INJ033", "DXCCSR_INJ034", "DXCCSR_INJ035", "DXCCSR_INJ036", "DXCCSR_INJ037", "DXCCSR_INJ038", "DXCCSR_INJ039", "DXCCSR_INJ040", "DXCCSR_INJ041", "DXCCSR_INJ042", "DXCCSR_INJ043", "DXCCSR_INJ044", "DXCCSR_INJ045", "DXCCSR_INJ046", "DXCCSR_INJ047", "DXCCSR_INJ048", "DXCCSR_INJ049", "DXCCSR_INJ050", "DXCCSR_INJ051", "DXCCSR_INJ052", "DXCCSR_INJ053", "DXCCSR_INJ054", "DXCCSR_INJ055", "DXCCSR_INJ056", "DXCCSR_INJ057", "DXCCSR_INJ058", "DXCCSR_INJ059", "DXCCSR_INJ060", "DXCCSR_INJ061", "DXCCSR_INJ062", "DXCCSR_INJ063", "DXCCSR_INJ064", "DXCCSR_INJ065", "DXCCSR_INJ066", "DXCCSR_INJ067", "DXCCSR_INJ068", "DXCCSR_INJ069", "DXCCSR_INJ070", "DXCCSR_INJ071", "DXCCSR_INJ072", "DXCCSR_INJ073", "DXCCSR_INJ074", "DXCCSR_INJ075", "DXCCSR_INJ076", "DXCCSR_MAL001", "DXCCSR_MAL002", "DXCCSR_MAL003", "DXCCSR_MAL004", "DXCCSR_MAL005", "DXCCSR_MAL006", "DXCCSR_MAL007", "DXCCSR_MAL008", "DXCCSR_MAL009", "DXCCSR_MAL010", "DXCCSR_MBD001", "DXCCSR_MBD002", "DXCCSR_MBD003", "DXCCSR_MBD004", "DXCCSR_MBD005", "DXCCSR_MBD006", "DXCCSR_MBD007", "DXCCSR_MBD008", "DXCCSR_MBD009", "DXCCSR_MBD010", "DXCCSR_MBD011", "DXCCSR_MBD012", "DXCCSR_MBD013", "DXCCSR_MBD014", "DXCCSR_MBD017", "DXCCSR_MBD018", "DXCCSR_MBD019", "DXCCSR_MBD020", "DXCCSR_MBD021", "DXCCSR_MBD022", "DXCCSR_MBD023", "DXCCSR_MBD024", "DXCCSR_MBD025", "DXCCSR_MBD026", "DXCCSR_MBD027", "DXCCSR_MBD028", "DXCCSR_MBD029", "DXCCSR_MBD030", "DXCCSR_MBD031", "DXCCSR_MBD032", "DXCCSR_MBD033", "DXCCSR_MBD034", "DXCCSR_MUS001", "DXCCSR_MUS002", "DXCCSR_MUS003", "DXCCSR_MUS004", "DXCCSR_MUS005", "DXCCSR_MUS006", "DXCCSR_MUS007", "DXCCSR_MUS008", "DXCCSR_MUS009", "DXCCSR_MUS010", "DXCCSR_MUS011", "DXCCSR_MUS012", "DXCCSR_MUS013", "DXCCSR_MUS014", "DXCCSR_MUS015", "DXCCSR_MUS016", "DXCCSR_MUS017", "DXCCSR_MUS018", "DXCCSR_MUS019", "DXCCSR_MUS020", "DXCCSR_MUS021", "DXCCSR_MUS022", "DXCCSR_MUS023", "DXCCSR_MUS024", "DXCCSR_MUS025", "DXCCSR_MUS026", "DXCCSR_MUS027", "DXCCSR_MUS028", "DXCCSR_MUS029", "DXCCSR_MUS030", "DXCCSR_MUS031", "DXCCSR_MUS032", "DXCCSR_MUS033", "DXCCSR_MUS034", "DXCCSR_MUS035", "DXCCSR_MUS036", "DXCCSR_MUS037", "DXCCSR_MUS038", "DXCCSR_NEO001", "DXCCSR_NEO002", "DXCCSR_NEO003", "DXCCSR_NEO004", "DXCCSR_NEO005", "DXCCSR_NEO006", "DXCCSR_NEO007", "DXCCSR_NEO008", "DXCCSR_NEO009", "DXCCSR_NEO010", "DXCCSR_NEO011", "DXCCSR_NEO012", "DXCCSR_NEO013", "DXCCSR_NEO014", "DXCCSR_NEO015", "DXCCSR_NEO016", "DXCCSR_NEO017", "DXCCSR_NEO018", "DXCCSR_NEO019", "DXCCSR_NEO020", "DXCCSR_NEO021", "DXCCSR_NEO022", "DXCCSR_NEO023", "DXCCSR_NEO024", "DXCCSR_NEO025", "DXCCSR_NEO026", "DXCCSR_NEO027", "DXCCSR_NEO028", "DXCCSR_NEO029", "DXCCSR_NEO030", "DXCCSR_NEO031", "DXCCSR_NEO032", "DXCCSR_NEO033", "DXCCSR_NEO034", "DXCCSR_NEO035", "DXCCSR_NEO036", "DXCCSR_NEO037", "DXCCSR_NEO038", "DXCCSR_NEO039", "DXCCSR_NEO040", "DXCCSR_NEO041", "DXCCSR_NEO042", "DXCCSR_NEO043", "DXCCSR_NEO044", "DXCCSR_NEO045", "DXCCSR_NEO046", "DXCCSR_NEO047", "DXCCSR_NEO048", "DXCCSR_NEO049", "DXCCSR_NEO050", "DXCCSR_NEO051", "DXCCSR_NEO052", "DXCCSR_NEO053", "DXCCSR_NEO054", "DXCCSR_NEO055", "DXCCSR_NEO056", "DXCCSR_NEO057", "DXCCSR_NEO058", "DXCCSR_NEO059", "DXCCSR_NEO060", "DXCCSR_NEO061", "DXCCSR_NEO062", "DXCCSR_NEO063", "DXCCSR_NEO064", "DXCCSR_NEO065", "DXCCSR_NEO066", "DXCCSR_NEO067", "DXCCSR_NEO068", "DXCCSR_NEO069", "DXCCSR_NEO070", "DXCCSR_NEO071", "DXCCSR_NEO072", "DXCCSR_NEO073", "DXCCSR_NEO074", "DXCCSR_NVS001", "DXCCSR_NVS002", "DXCCSR_NVS003", "DXCCSR_NVS004", "DXCCSR_NVS005", "DXCCSR_NVS006", "DXCCSR_NVS007", "DXCCSR_NVS008", "DXCCSR_NVS009", "DXCCSR_NVS010", "DXCCSR_NVS011", "DXCCSR_NVS012", "DXCCSR_NVS013", "DXCCSR_NVS014", "DXCCSR_NVS015", "DXCCSR_NVS016", "DXCCSR_NVS017", "DXCCSR_NVS018", "DXCCSR_NVS019", "DXCCSR_NVS020", "DXCCSR_NVS021", "DXCCSR_NVS022", "DXCCSR_PNL001", "DXCCSR_PNL002", "DXCCSR_PNL003", "DXCCSR_PNL004", "DXCCSR_PNL005", "DXCCSR_PNL006", "DXCCSR_PNL007", "DXCCSR_PNL008", "DXCCSR_PNL009", "DXCCSR_PNL010", "DXCCSR_PNL011", "DXCCSR_PNL012", "DXCCSR_PNL013", "DXCCSR_PNL014", "DXCCSR_PNL015", "DXCCSR_PRG001", "DXCCSR_PRG002", "DXCCSR_PRG003", "DXCCSR_PRG004", "DXCCSR_PRG005", "DXCCSR_PRG006", "DXCCSR_PRG007", "DXCCSR_PRG008", "DXCCSR_PRG009", "DXCCSR_PRG010", "DXCCSR_PRG011", "DXCCSR_PRG012", "DXCCSR_PRG013", "DXCCSR_PRG014", "DXCCSR_PRG015", "DXCCSR_PRG016", "DXCCSR_PRG017", "DXCCSR_PRG018", "DXCCSR_PRG019", "DXCCSR_PRG020", "DXCCSR_PRG021", "DXCCSR_PRG022", "DXCCSR_PRG023", "DXCCSR_PRG024", "DXCCSR_PRG025", "DXCCSR_PRG026", "DXCCSR_PRG027", "DXCCSR_PRG028", "DXCCSR_PRG029", "DXCCSR_PRG030", "DXCCSR_RSP001", "DXCCSR_RSP002", "DXCCSR_RSP003", "DXCCSR_RSP004", "DXCCSR_RSP005", "DXCCSR_RSP006", "DXCCSR_RSP007", "DXCCSR_RSP008", "DXCCSR_RSP009", "DXCCSR_RSP010", "DXCCSR_RSP011", "DXCCSR_RSP012", "DXCCSR_RSP013", "DXCCSR_RSP014", "DXCCSR_RSP015", "DXCCSR_RSP016", "DXCCSR_RSP017", "DXCCSR_SKN001", "DXCCSR_SKN002", "DXCCSR_SKN003", "DXCCSR_SKN004", "DXCCSR_SKN005", "DXCCSR_SKN006", "DXCCSR_SKN007", "DXCCSR_SYM001", "DXCCSR_SYM002", "DXCCSR_SYM003", "DXCCSR_SYM004", "DXCCSR_SYM005", "DXCCSR_SYM006", "DXCCSR_SYM007", "DXCCSR_SYM008", "DXCCSR_SYM009", "DXCCSR_SYM010", "DXCCSR_SYM011", "DXCCSR_SYM012", "DXCCSR_SYM013", "DXCCSR_SYM014", "DXCCSR_SYM015", "DXCCSR_SYM016", "DXCCSR_SYM017", "DXCCSR_DEFAULT_DX1", "DXCCSR_VERSION")
  ),
  col_types = cols(
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    DXCCSR_BLD001 = col_integer(),
    DXCCSR_BLD002 = col_integer(),
    DXCCSR_BLD003 = col_integer(),
    DXCCSR_BLD004 = col_integer(),
    DXCCSR_BLD005 = col_integer(),
    DXCCSR_BLD006 = col_integer(),
    DXCCSR_BLD007 = col_integer(),
    DXCCSR_BLD008 = col_integer(),
    DXCCSR_BLD009 = col_integer(),
    DXCCSR_BLD010 = col_integer(),
    DXCCSR_CIR001 = col_integer(),
    DXCCSR_CIR002 = col_integer(),
    DXCCSR_CIR003 = col_integer(),
    DXCCSR_CIR004 = col_integer(),
    DXCCSR_CIR005 = col_integer(),
    DXCCSR_CIR006 = col_integer(),
    DXCCSR_CIR007 = col_integer(),
    DXCCSR_CIR008 = col_integer(),
    DXCCSR_CIR009 = col_integer(),
    DXCCSR_CIR010 = col_integer(),
    DXCCSR_CIR011 = col_integer(),
    DXCCSR_CIR012 = col_integer(),
    DXCCSR_CIR013 = col_integer(),
    DXCCSR_CIR014 = col_integer(),
    DXCCSR_CIR015 = col_integer(),
    DXCCSR_CIR016 = col_integer(),
    DXCCSR_CIR017 = col_integer(),
    DXCCSR_CIR018 = col_integer(),
    DXCCSR_CIR019 = col_integer(),
    DXCCSR_CIR020 = col_integer(),
    DXCCSR_CIR021 = col_integer(),
    DXCCSR_CIR022 = col_integer(),
    DXCCSR_CIR023 = col_integer(),
    DXCCSR_CIR024 = col_integer(),
    DXCCSR_CIR025 = col_integer(),
    DXCCSR_CIR026 = col_integer(),
    DXCCSR_CIR027 = col_integer(),
    DXCCSR_CIR028 = col_integer(),
    DXCCSR_CIR029 = col_integer(),
    DXCCSR_CIR030 = col_integer(),
    DXCCSR_CIR031 = col_integer(),
    DXCCSR_CIR032 = col_integer(),
    DXCCSR_CIR033 = col_integer(),
    DXCCSR_CIR034 = col_integer(),
    DXCCSR_CIR035 = col_integer(),
    DXCCSR_CIR036 = col_integer(),
    DXCCSR_CIR037 = col_integer(),
    DXCCSR_CIR038 = col_integer(),
    DXCCSR_CIR039 = col_integer(),
    DXCCSR_DIG001 = col_integer(),
    DXCCSR_DIG002 = col_integer(),
    DXCCSR_DIG003 = col_integer(),
    DXCCSR_DIG004 = col_integer(),
    DXCCSR_DIG005 = col_integer(),
    DXCCSR_DIG006 = col_integer(),
    DXCCSR_DIG007 = col_integer(),
    DXCCSR_DIG008 = col_integer(),
    DXCCSR_DIG009 = col_integer(),
    DXCCSR_DIG010 = col_integer(),
    DXCCSR_DIG011 = col_integer(),
    DXCCSR_DIG012 = col_integer(),
    DXCCSR_DIG013 = col_integer(),
    DXCCSR_DIG014 = col_integer(),
    DXCCSR_DIG015 = col_integer(),
    DXCCSR_DIG016 = col_integer(),
    DXCCSR_DIG017 = col_integer(),
    DXCCSR_DIG018 = col_integer(),
    DXCCSR_DIG019 = col_integer(),
    DXCCSR_DIG020 = col_integer(),
    DXCCSR_DIG021 = col_integer(),
    DXCCSR_DIG022 = col_integer(),
    DXCCSR_DIG023 = col_integer(),
    DXCCSR_DIG024 = col_integer(),
    DXCCSR_DIG025 = col_integer(),
    DXCCSR_EAR001 = col_integer(),
    DXCCSR_EAR002 = col_integer(),
    DXCCSR_EAR003 = col_integer(),
    DXCCSR_EAR004 = col_integer(),
    DXCCSR_EAR005 = col_integer(),
    DXCCSR_EAR006 = col_integer(),
    DXCCSR_END001 = col_integer(),
    DXCCSR_END002 = col_integer(),
    DXCCSR_END003 = col_integer(),
    DXCCSR_END004 = col_integer(),
    DXCCSR_END005 = col_integer(),
    DXCCSR_END006 = col_integer(),
    DXCCSR_END007 = col_integer(),
    DXCCSR_END008 = col_integer(),
    DXCCSR_END009 = col_integer(),
    DXCCSR_END010 = col_integer(),
    DXCCSR_END011 = col_integer(),
    DXCCSR_END012 = col_integer(),
    DXCCSR_END013 = col_integer(),
    DXCCSR_END014 = col_integer(),
    DXCCSR_END015 = col_integer(),
    DXCCSR_END016 = col_integer(),
    DXCCSR_END017 = col_integer(),
    DXCCSR_EXT001 = col_integer(),
    DXCCSR_EXT002 = col_integer(),
    DXCCSR_EXT003 = col_integer(),
    DXCCSR_EXT004 = col_integer(),
    DXCCSR_EXT005 = col_integer(),
    DXCCSR_EXT006 = col_integer(),
    DXCCSR_EXT007 = col_integer(),
    DXCCSR_EXT008 = col_integer(),
    DXCCSR_EXT009 = col_integer(),
    DXCCSR_EXT010 = col_integer(),
    DXCCSR_EXT011 = col_integer(),
    DXCCSR_EXT012 = col_integer(),
    DXCCSR_EXT013 = col_integer(),
    DXCCSR_EXT014 = col_integer(),
    DXCCSR_EXT015 = col_integer(),
    DXCCSR_EXT016 = col_integer(),
    DXCCSR_EXT017 = col_integer(),
    DXCCSR_EXT018 = col_integer(),
    DXCCSR_EXT019 = col_integer(),
    DXCCSR_EXT020 = col_integer(),
    DXCCSR_EXT021 = col_integer(),
    DXCCSR_EXT022 = col_integer(),
    DXCCSR_EXT023 = col_integer(),
    DXCCSR_EXT024 = col_integer(),
    DXCCSR_EXT025 = col_integer(),
    DXCCSR_EXT026 = col_integer(),
    DXCCSR_EXT027 = col_integer(),
    DXCCSR_EXT028 = col_integer(),
    DXCCSR_EXT029 = col_integer(),
    DXCCSR_EXT030 = col_integer(),
    DXCCSR_EYE001 = col_integer(),
    DXCCSR_EYE002 = col_integer(),
    DXCCSR_EYE003 = col_integer(),
    DXCCSR_EYE004 = col_integer(),
    DXCCSR_EYE005 = col_integer(),
    DXCCSR_EYE006 = col_integer(),
    DXCCSR_EYE007 = col_integer(),
    DXCCSR_EYE008 = col_integer(),
    DXCCSR_EYE009 = col_integer(),
    DXCCSR_EYE010 = col_integer(),
    DXCCSR_EYE011 = col_integer(),
    DXCCSR_EYE012 = col_integer(),
    DXCCSR_FAC001 = col_integer(),
    DXCCSR_FAC002 = col_integer(),
    DXCCSR_FAC003 = col_integer(),
    DXCCSR_FAC004 = col_integer(),
    DXCCSR_FAC005 = col_integer(),
    DXCCSR_FAC006 = col_integer(),
    DXCCSR_FAC007 = col_integer(),
    DXCCSR_FAC008 = col_integer(),
    DXCCSR_FAC009 = col_integer(),
    DXCCSR_FAC010 = col_integer(),
    DXCCSR_FAC011 = col_integer(),
    DXCCSR_FAC012 = col_integer(),
    DXCCSR_FAC013 = col_integer(),
    DXCCSR_FAC014 = col_integer(),
    DXCCSR_FAC015 = col_integer(),
    DXCCSR_FAC016 = col_integer(),
    DXCCSR_FAC017 = col_integer(),
    DXCCSR_FAC018 = col_integer(),
    DXCCSR_FAC019 = col_integer(),
    DXCCSR_FAC020 = col_integer(),
    DXCCSR_FAC021 = col_integer(),
    DXCCSR_FAC022 = col_integer(),
    DXCCSR_FAC023 = col_integer(),
    DXCCSR_FAC024 = col_integer(),
    DXCCSR_FAC025 = col_integer(),
    DXCCSR_GEN001 = col_integer(),
    DXCCSR_GEN002 = col_integer(),
    DXCCSR_GEN003 = col_integer(),
    DXCCSR_GEN004 = col_integer(),
    DXCCSR_GEN005 = col_integer(),
    DXCCSR_GEN006 = col_integer(),
    DXCCSR_GEN007 = col_integer(),
    DXCCSR_GEN008 = col_integer(),
    DXCCSR_GEN009 = col_integer(),
    DXCCSR_GEN010 = col_integer(),
    DXCCSR_GEN011 = col_integer(),
    DXCCSR_GEN012 = col_integer(),
    DXCCSR_GEN013 = col_integer(),
    DXCCSR_GEN014 = col_integer(),
    DXCCSR_GEN015 = col_integer(),
    DXCCSR_GEN016 = col_integer(),
    DXCCSR_GEN017 = col_integer(),
    DXCCSR_GEN018 = col_integer(),
    DXCCSR_GEN019 = col_integer(),
    DXCCSR_GEN020 = col_integer(),
    DXCCSR_GEN021 = col_integer(),
    DXCCSR_GEN022 = col_integer(),
    DXCCSR_GEN023 = col_integer(),
    DXCCSR_GEN024 = col_integer(),
    DXCCSR_GEN025 = col_integer(),
    DXCCSR_GEN026 = col_integer(),
    DXCCSR_INF001 = col_integer(),
    DXCCSR_INF002 = col_integer(),
    DXCCSR_INF003 = col_integer(),
    DXCCSR_INF004 = col_integer(),
    DXCCSR_INF005 = col_integer(),
    DXCCSR_INF006 = col_integer(),
    DXCCSR_INF007 = col_integer(),
    DXCCSR_INF008 = col_integer(),
    DXCCSR_INF009 = col_integer(),
    DXCCSR_INF010 = col_integer(),
    DXCCSR_INF011 = col_integer(),
    DXCCSR_INF012 = col_integer(),
    DXCCSR_INJ001 = col_integer(),
    DXCCSR_INJ002 = col_integer(),
    DXCCSR_INJ003 = col_integer(),
    DXCCSR_INJ004 = col_integer(),
    DXCCSR_INJ005 = col_integer(),
    DXCCSR_INJ006 = col_integer(),
    DXCCSR_INJ007 = col_integer(),
    DXCCSR_INJ008 = col_integer(),
    DXCCSR_INJ009 = col_integer(),
    DXCCSR_INJ010 = col_integer(),
    DXCCSR_INJ011 = col_integer(),
    DXCCSR_INJ012 = col_integer(),
    DXCCSR_INJ013 = col_integer(),
    DXCCSR_INJ014 = col_integer(),
    DXCCSR_INJ015 = col_integer(),
    DXCCSR_INJ016 = col_integer(),
    DXCCSR_INJ017 = col_integer(),
    DXCCSR_INJ018 = col_integer(),
    DXCCSR_INJ019 = col_integer(),
    DXCCSR_INJ020 = col_integer(),
    DXCCSR_INJ021 = col_integer(),
    DXCCSR_INJ022 = col_integer(),
    DXCCSR_INJ023 = col_integer(),
    DXCCSR_INJ024 = col_integer(),
    DXCCSR_INJ025 = col_integer(),
    DXCCSR_INJ026 = col_integer(),
    DXCCSR_INJ027 = col_integer(),
    DXCCSR_INJ028 = col_integer(),
    DXCCSR_INJ029 = col_integer(),
    DXCCSR_INJ030 = col_integer(),
    DXCCSR_INJ031 = col_integer(),
    DXCCSR_INJ032 = col_integer(),
    DXCCSR_INJ033 = col_integer(),
    DXCCSR_INJ034 = col_integer(),
    DXCCSR_INJ035 = col_integer(),
    DXCCSR_INJ036 = col_integer(),
    DXCCSR_INJ037 = col_integer(),
    DXCCSR_INJ038 = col_integer(),
    DXCCSR_INJ039 = col_integer(),
    DXCCSR_INJ040 = col_integer(),
    DXCCSR_INJ041 = col_integer(),
    DXCCSR_INJ042 = col_integer(),
    DXCCSR_INJ043 = col_integer(),
    DXCCSR_INJ044 = col_integer(),
    DXCCSR_INJ045 = col_integer(),
    DXCCSR_INJ046 = col_integer(),
    DXCCSR_INJ047 = col_integer(),
    DXCCSR_INJ048 = col_integer(),
    DXCCSR_INJ049 = col_integer(),
    DXCCSR_INJ050 = col_integer(),
    DXCCSR_INJ051 = col_integer(),
    DXCCSR_INJ052 = col_integer(),
    DXCCSR_INJ053 = col_integer(),
    DXCCSR_INJ054 = col_integer(),
    DXCCSR_INJ055 = col_integer(),
    DXCCSR_INJ056 = col_integer(),
    DXCCSR_INJ057 = col_integer(),
    DXCCSR_INJ058 = col_integer(),
    DXCCSR_INJ059 = col_integer(),
    DXCCSR_INJ060 = col_integer(),
    DXCCSR_INJ061 = col_integer(),
    DXCCSR_INJ062 = col_integer(),
    DXCCSR_INJ063 = col_integer(),
    DXCCSR_INJ064 = col_integer(),
    DXCCSR_INJ065 = col_integer(),
    DXCCSR_INJ066 = col_integer(),
    DXCCSR_INJ067 = col_integer(),
    DXCCSR_INJ068 = col_integer(),
    DXCCSR_INJ069 = col_integer(),
    DXCCSR_INJ070 = col_integer(),
    DXCCSR_INJ071 = col_integer(),
    DXCCSR_INJ072 = col_integer(),
    DXCCSR_INJ073 = col_integer(),
    DXCCSR_INJ074 = col_integer(),
    DXCCSR_INJ075 = col_integer(),
    DXCCSR_INJ076 = col_integer(),
    DXCCSR_MAL001 = col_integer(),
    DXCCSR_MAL002 = col_integer(),
    DXCCSR_MAL003 = col_integer(),
    DXCCSR_MAL004 = col_integer(),
    DXCCSR_MAL005 = col_integer(),
    DXCCSR_MAL006 = col_integer(),
    DXCCSR_MAL007 = col_integer(),
    DXCCSR_MAL008 = col_integer(),
    DXCCSR_MAL009 = col_integer(),
    DXCCSR_MAL010 = col_integer(),
    DXCCSR_MBD001 = col_integer(),
    DXCCSR_MBD002 = col_integer(),
    DXCCSR_MBD003 = col_integer(),
    DXCCSR_MBD004 = col_integer(),
    DXCCSR_MBD005 = col_integer(),
    DXCCSR_MBD006 = col_integer(),
    DXCCSR_MBD007 = col_integer(),
    DXCCSR_MBD008 = col_integer(),
    DXCCSR_MBD009 = col_integer(),
    DXCCSR_MBD010 = col_integer(),
    DXCCSR_MBD011 = col_integer(),
    DXCCSR_MBD012 = col_integer(),
    DXCCSR_MBD013 = col_integer(),
    DXCCSR_MBD014 = col_integer(),
    DXCCSR_MBD017 = col_integer(),
    DXCCSR_MBD018 = col_integer(),
    DXCCSR_MBD019 = col_integer(),
    DXCCSR_MBD020 = col_integer(),
    DXCCSR_MBD021 = col_integer(),
    DXCCSR_MBD022 = col_integer(),
    DXCCSR_MBD023 = col_integer(),
    DXCCSR_MBD024 = col_integer(),
    DXCCSR_MBD025 = col_integer(),
    DXCCSR_MBD026 = col_integer(),
    DXCCSR_MBD027 = col_integer(),
    DXCCSR_MBD028 = col_integer(),
    DXCCSR_MBD029 = col_integer(),
    DXCCSR_MBD030 = col_integer(),
    DXCCSR_MBD031 = col_integer(),
    DXCCSR_MBD032 = col_integer(),
    DXCCSR_MBD033 = col_integer(),
    DXCCSR_MBD034 = col_integer(),
    DXCCSR_MUS001 = col_integer(),
    DXCCSR_MUS002 = col_integer(),
    DXCCSR_MUS003 = col_integer(),
    DXCCSR_MUS004 = col_integer(),
    DXCCSR_MUS005 = col_integer(),
    DXCCSR_MUS006 = col_integer(),
    DXCCSR_MUS007 = col_integer(),
    DXCCSR_MUS008 = col_integer(),
    DXCCSR_MUS009 = col_integer(),
    DXCCSR_MUS010 = col_integer(),
    DXCCSR_MUS011 = col_integer(),
    DXCCSR_MUS012 = col_integer(),
    DXCCSR_MUS013 = col_integer(),
    DXCCSR_MUS014 = col_integer(),
    DXCCSR_MUS015 = col_integer(),
    DXCCSR_MUS016 = col_integer(),
    DXCCSR_MUS017 = col_integer(),
    DXCCSR_MUS018 = col_integer(),
    DXCCSR_MUS019 = col_integer(),
    DXCCSR_MUS020 = col_integer(),
    DXCCSR_MUS021 = col_integer(),
    DXCCSR_MUS022 = col_integer(),
    DXCCSR_MUS023 = col_integer(),
    DXCCSR_MUS024 = col_integer(),
    DXCCSR_MUS025 = col_integer(),
    DXCCSR_MUS026 = col_integer(),
    DXCCSR_MUS027 = col_integer(),
    DXCCSR_MUS028 = col_integer(),
    DXCCSR_MUS029 = col_integer(),
    DXCCSR_MUS030 = col_integer(),
    DXCCSR_MUS031 = col_integer(),
    DXCCSR_MUS032 = col_integer(),
    DXCCSR_MUS033 = col_integer(),
    DXCCSR_MUS034 = col_integer(),
    DXCCSR_MUS035 = col_integer(),
    DXCCSR_MUS036 = col_integer(),
    DXCCSR_MUS037 = col_integer(),
    DXCCSR_MUS038 = col_integer(),
    DXCCSR_NEO001 = col_integer(),
    DXCCSR_NEO002 = col_integer(),
    DXCCSR_NEO003 = col_integer(),
    DXCCSR_NEO004 = col_integer(),
    DXCCSR_NEO005 = col_integer(),
    DXCCSR_NEO006 = col_integer(),
    DXCCSR_NEO007 = col_integer(),
    DXCCSR_NEO008 = col_integer(),
    DXCCSR_NEO009 = col_integer(),
    DXCCSR_NEO010 = col_integer(),
    DXCCSR_NEO011 = col_integer(),
    DXCCSR_NEO012 = col_integer(),
    DXCCSR_NEO013 = col_integer(),
    DXCCSR_NEO014 = col_integer(),
    DXCCSR_NEO015 = col_integer(),
    DXCCSR_NEO016 = col_integer(),
    DXCCSR_NEO017 = col_integer(),
    DXCCSR_NEO018 = col_integer(),
    DXCCSR_NEO019 = col_integer(),
    DXCCSR_NEO020 = col_integer(),
    DXCCSR_NEO021 = col_integer(),
    DXCCSR_NEO022 = col_integer(),
    DXCCSR_NEO023 = col_integer(),
    DXCCSR_NEO024 = col_integer(),
    DXCCSR_NEO025 = col_integer(),
    DXCCSR_NEO026 = col_integer(),
    DXCCSR_NEO027 = col_integer(),
    DXCCSR_NEO028 = col_integer(),
    DXCCSR_NEO029 = col_integer(),
    DXCCSR_NEO030 = col_integer(),
    DXCCSR_NEO031 = col_integer(),
    DXCCSR_NEO032 = col_integer(),
    DXCCSR_NEO033 = col_integer(),
    DXCCSR_NEO034 = col_integer(),
    DXCCSR_NEO035 = col_integer(),
    DXCCSR_NEO036 = col_integer(),
    DXCCSR_NEO037 = col_integer(),
    DXCCSR_NEO038 = col_integer(),
    DXCCSR_NEO039 = col_integer(),
    DXCCSR_NEO040 = col_integer(),
    DXCCSR_NEO041 = col_integer(),
    DXCCSR_NEO042 = col_integer(),
    DXCCSR_NEO043 = col_integer(),
    DXCCSR_NEO044 = col_integer(),
    DXCCSR_NEO045 = col_integer(),
    DXCCSR_NEO046 = col_integer(),
    DXCCSR_NEO047 = col_integer(),
    DXCCSR_NEO048 = col_integer(),
    DXCCSR_NEO049 = col_integer(),
    DXCCSR_NEO050 = col_integer(),
    DXCCSR_NEO051 = col_integer(),
    DXCCSR_NEO052 = col_integer(),
    DXCCSR_NEO053 = col_integer(),
    DXCCSR_NEO054 = col_integer(),
    DXCCSR_NEO055 = col_integer(),
    DXCCSR_NEO056 = col_integer(),
    DXCCSR_NEO057 = col_integer(),
    DXCCSR_NEO058 = col_integer(),
    DXCCSR_NEO059 = col_integer(),
    DXCCSR_NEO060 = col_integer(),
    DXCCSR_NEO061 = col_integer(),
    DXCCSR_NEO062 = col_integer(),
    DXCCSR_NEO063 = col_integer(),
    DXCCSR_NEO064 = col_integer(),
    DXCCSR_NEO065 = col_integer(),
    DXCCSR_NEO066 = col_integer(),
    DXCCSR_NEO067 = col_integer(),
    DXCCSR_NEO068 = col_integer(),
    DXCCSR_NEO069 = col_integer(),
    DXCCSR_NEO070 = col_integer(),
    DXCCSR_NEO071 = col_integer(),
    DXCCSR_NEO072 = col_integer(),
    DXCCSR_NEO073 = col_integer(),
    DXCCSR_NEO074 = col_integer(),
    DXCCSR_NVS001 = col_integer(),
    DXCCSR_NVS002 = col_integer(),
    DXCCSR_NVS003 = col_integer(),
    DXCCSR_NVS004 = col_integer(),
    DXCCSR_NVS005 = col_integer(),
    DXCCSR_NVS006 = col_integer(),
    DXCCSR_NVS007 = col_integer(),
    DXCCSR_NVS008 = col_integer(),
    DXCCSR_NVS009 = col_integer(),
    DXCCSR_NVS010 = col_integer(),
    DXCCSR_NVS011 = col_integer(),
    DXCCSR_NVS012 = col_integer(),
    DXCCSR_NVS013 = col_integer(),
    DXCCSR_NVS014 = col_integer(),
    DXCCSR_NVS015 = col_integer(),
    DXCCSR_NVS016 = col_integer(),
    DXCCSR_NVS017 = col_integer(),
    DXCCSR_NVS018 = col_integer(),
    DXCCSR_NVS019 = col_integer(),
    DXCCSR_NVS020 = col_integer(),
    DXCCSR_NVS021 = col_integer(),
    DXCCSR_NVS022 = col_integer(),
    DXCCSR_PNL001 = col_integer(),
    DXCCSR_PNL002 = col_integer(),
    DXCCSR_PNL003 = col_integer(),
    DXCCSR_PNL004 = col_integer(),
    DXCCSR_PNL005 = col_integer(),
    DXCCSR_PNL006 = col_integer(),
    DXCCSR_PNL007 = col_integer(),
    DXCCSR_PNL008 = col_integer(),
    DXCCSR_PNL009 = col_integer(),
    DXCCSR_PNL010 = col_integer(),
    DXCCSR_PNL011 = col_integer(),
    DXCCSR_PNL012 = col_integer(),
    DXCCSR_PNL013 = col_integer(),
    DXCCSR_PNL014 = col_integer(),
    DXCCSR_PNL015 = col_integer(),
    DXCCSR_PRG001 = col_integer(),
    DXCCSR_PRG002 = col_integer(),
    DXCCSR_PRG003 = col_integer(),
    DXCCSR_PRG004 = col_integer(),
    DXCCSR_PRG005 = col_integer(),
    DXCCSR_PRG006 = col_integer(),
    DXCCSR_PRG007 = col_integer(),
    DXCCSR_PRG008 = col_integer(),
    DXCCSR_PRG009 = col_integer(),
    DXCCSR_PRG010 = col_integer(),
    DXCCSR_PRG011 = col_integer(),
    DXCCSR_PRG012 = col_integer(),
    DXCCSR_PRG013 = col_integer(),
    DXCCSR_PRG014 = col_integer(),
    DXCCSR_PRG015 = col_integer(),
    DXCCSR_PRG016 = col_integer(),
    DXCCSR_PRG017 = col_integer(),
    DXCCSR_PRG018 = col_integer(),
    DXCCSR_PRG019 = col_integer(),
    DXCCSR_PRG020 = col_integer(),
    DXCCSR_PRG021 = col_integer(),
    DXCCSR_PRG022 = col_integer(),
    DXCCSR_PRG023 = col_integer(),
    DXCCSR_PRG024 = col_integer(),
    DXCCSR_PRG025 = col_integer(),
    DXCCSR_PRG026 = col_integer(),
    DXCCSR_PRG027 = col_integer(),
    DXCCSR_PRG028 = col_integer(),
    DXCCSR_PRG029 = col_integer(),
    DXCCSR_PRG030 = col_integer(),
    DXCCSR_RSP001 = col_integer(),
    DXCCSR_RSP002 = col_integer(),
    DXCCSR_RSP003 = col_integer(),
    DXCCSR_RSP004 = col_integer(),
    DXCCSR_RSP005 = col_integer(),
    DXCCSR_RSP006 = col_integer(),
    DXCCSR_RSP007 = col_integer(),
    DXCCSR_RSP008 = col_integer(),
    DXCCSR_RSP009 = col_integer(),
    DXCCSR_RSP010 = col_integer(),
    DXCCSR_RSP011 = col_integer(),
    DXCCSR_RSP012 = col_integer(),
    DXCCSR_RSP013 = col_integer(),
    DXCCSR_RSP014 = col_integer(),
    DXCCSR_RSP015 = col_integer(),
    DXCCSR_RSP016 = col_integer(),
    DXCCSR_RSP017 = col_integer(),
    DXCCSR_SKN001 = col_integer(),
    DXCCSR_SKN002 = col_integer(),
    DXCCSR_SKN003 = col_integer(),
    DXCCSR_SKN004 = col_integer(),
    DXCCSR_SKN005 = col_integer(),
    DXCCSR_SKN006 = col_integer(),
    DXCCSR_SKN007 = col_integer(),
    DXCCSR_SYM001 = col_integer(),
    DXCCSR_SYM002 = col_integer(),
    DXCCSR_SYM003 = col_integer(),
    DXCCSR_SYM004 = col_integer(),
    DXCCSR_SYM005 = col_integer(),
    DXCCSR_SYM006 = col_integer(),
    DXCCSR_SYM007 = col_integer(),
    DXCCSR_SYM008 = col_integer(),
    DXCCSR_SYM009 = col_integer(),
    DXCCSR_SYM010 = col_integer(),
    DXCCSR_SYM011 = col_integer(),
    DXCCSR_SYM012 = col_integer(),
    DXCCSR_SYM013 = col_integer(),
    DXCCSR_SYM014 = col_integer(),
    DXCCSR_SYM015 = col_integer(),
    DXCCSR_SYM016 = col_integer(),
    DXCCSR_SYM017 = col_integer(),
    DXCCSR_DEFAULT_DX1 = col_character(),
    DXCCSR_VERSION = col_character()
  )
)

# Assign labels
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$DXCCSR_BLD001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD001"
var_label(data$DXCCSR_BLD002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD002"
var_label(data$DXCCSR_BLD003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD003"
var_label(data$DXCCSR_BLD004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD004"
var_label(data$DXCCSR_BLD005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD005"
var_label(data$DXCCSR_BLD006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD006"
var_label(data$DXCCSR_BLD007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD007"
var_label(data$DXCCSR_BLD008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD008"
var_label(data$DXCCSR_BLD009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD009"
var_label(data$DXCCSR_BLD010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR BLD010"
var_label(data$DXCCSR_CIR001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR001"
var_label(data$DXCCSR_CIR002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR002"
var_label(data$DXCCSR_CIR003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR003"
var_label(data$DXCCSR_CIR004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR004"
var_label(data$DXCCSR_CIR005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR005"
var_label(data$DXCCSR_CIR006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR006"
var_label(data$DXCCSR_CIR007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR007"
var_label(data$DXCCSR_CIR008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR008"
var_label(data$DXCCSR_CIR009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR009"
var_label(data$DXCCSR_CIR010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR010"
var_label(data$DXCCSR_CIR011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR011"
var_label(data$DXCCSR_CIR012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR012"
var_label(data$DXCCSR_CIR013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR013"
var_label(data$DXCCSR_CIR014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR014"
var_label(data$DXCCSR_CIR015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR015"
var_label(data$DXCCSR_CIR016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR016"
var_label(data$DXCCSR_CIR017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR017"
var_label(data$DXCCSR_CIR018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR018"
var_label(data$DXCCSR_CIR019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR019"
var_label(data$DXCCSR_CIR020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR020"
var_label(data$DXCCSR_CIR021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR021"
var_label(data$DXCCSR_CIR022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR022"
var_label(data$DXCCSR_CIR023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR023"
var_label(data$DXCCSR_CIR024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR024"
var_label(data$DXCCSR_CIR025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR025"
var_label(data$DXCCSR_CIR026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR026"
var_label(data$DXCCSR_CIR027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR027"
var_label(data$DXCCSR_CIR028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR028"
var_label(data$DXCCSR_CIR029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR029"
var_label(data$DXCCSR_CIR030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR030"
var_label(data$DXCCSR_CIR031) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR031"
var_label(data$DXCCSR_CIR032) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR032"
var_label(data$DXCCSR_CIR033) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR033"
var_label(data$DXCCSR_CIR034) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR034"
var_label(data$DXCCSR_CIR035) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR035"
var_label(data$DXCCSR_CIR036) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR036"
var_label(data$DXCCSR_CIR037) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR037"
var_label(data$DXCCSR_CIR038) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR038"
var_label(data$DXCCSR_CIR039) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR CIR039"
var_label(data$DXCCSR_DIG001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG001"
var_label(data$DXCCSR_DIG002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG002"
var_label(data$DXCCSR_DIG003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG003"
var_label(data$DXCCSR_DIG004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG004"
var_label(data$DXCCSR_DIG005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG005"
var_label(data$DXCCSR_DIG006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG006"
var_label(data$DXCCSR_DIG007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG007"
var_label(data$DXCCSR_DIG008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG008"
var_label(data$DXCCSR_DIG009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG009"
var_label(data$DXCCSR_DIG010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG010"
var_label(data$DXCCSR_DIG011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG011"
var_label(data$DXCCSR_DIG012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG012"
var_label(data$DXCCSR_DIG013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG013"
var_label(data$DXCCSR_DIG014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG014"
var_label(data$DXCCSR_DIG015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG015"
var_label(data$DXCCSR_DIG016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG016"
var_label(data$DXCCSR_DIG017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG017"
var_label(data$DXCCSR_DIG018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG018"
var_label(data$DXCCSR_DIG019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG019"
var_label(data$DXCCSR_DIG020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG020"
var_label(data$DXCCSR_DIG021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG021"
var_label(data$DXCCSR_DIG022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG022"
var_label(data$DXCCSR_DIG023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG023"
var_label(data$DXCCSR_DIG024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG024"
var_label(data$DXCCSR_DIG025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR DIG025"
var_label(data$DXCCSR_EAR001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR001"
var_label(data$DXCCSR_EAR002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR002"
var_label(data$DXCCSR_EAR003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR003"
var_label(data$DXCCSR_EAR004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR004"
var_label(data$DXCCSR_EAR005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR005"
var_label(data$DXCCSR_EAR006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EAR006"
var_label(data$DXCCSR_END001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END001"
var_label(data$DXCCSR_END002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END002"
var_label(data$DXCCSR_END003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END003"
var_label(data$DXCCSR_END004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END004"
var_label(data$DXCCSR_END005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END005"
var_label(data$DXCCSR_END006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END006"
var_label(data$DXCCSR_END007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END007"
var_label(data$DXCCSR_END008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END008"
var_label(data$DXCCSR_END009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END009"
var_label(data$DXCCSR_END010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END010"
var_label(data$DXCCSR_END011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END011"
var_label(data$DXCCSR_END012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END012"
var_label(data$DXCCSR_END013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END013"
var_label(data$DXCCSR_END014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END014"
var_label(data$DXCCSR_END015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END015"
var_label(data$DXCCSR_END016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END016"
var_label(data$DXCCSR_END017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR END017"
var_label(data$DXCCSR_EXT001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT001"
var_label(data$DXCCSR_EXT002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT002"
var_label(data$DXCCSR_EXT003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT003"
var_label(data$DXCCSR_EXT004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT004"
var_label(data$DXCCSR_EXT005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT005"
var_label(data$DXCCSR_EXT006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT006"
var_label(data$DXCCSR_EXT007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT007"
var_label(data$DXCCSR_EXT008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT008"
var_label(data$DXCCSR_EXT009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT009"
var_label(data$DXCCSR_EXT010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT010"
var_label(data$DXCCSR_EXT011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT011"
var_label(data$DXCCSR_EXT012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT012"
var_label(data$DXCCSR_EXT013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT013"
var_label(data$DXCCSR_EXT014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT014"
var_label(data$DXCCSR_EXT015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT015"
var_label(data$DXCCSR_EXT016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT016"
var_label(data$DXCCSR_EXT017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT017"
var_label(data$DXCCSR_EXT018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT018"
var_label(data$DXCCSR_EXT019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT019"
var_label(data$DXCCSR_EXT020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT020"
var_label(data$DXCCSR_EXT021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT021"
var_label(data$DXCCSR_EXT022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT022"
var_label(data$DXCCSR_EXT023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT023"
var_label(data$DXCCSR_EXT024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT024"
var_label(data$DXCCSR_EXT025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT025"
var_label(data$DXCCSR_EXT026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT026"
var_label(data$DXCCSR_EXT027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT027"
var_label(data$DXCCSR_EXT028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT028"
var_label(data$DXCCSR_EXT029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT029"
var_label(data$DXCCSR_EXT030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EXT030"
var_label(data$DXCCSR_EYE001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE001"
var_label(data$DXCCSR_EYE002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE002"
var_label(data$DXCCSR_EYE003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE003"
var_label(data$DXCCSR_EYE004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE004"
var_label(data$DXCCSR_EYE005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE005"
var_label(data$DXCCSR_EYE006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE006"
var_label(data$DXCCSR_EYE007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE007"
var_label(data$DXCCSR_EYE008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE008"
var_label(data$DXCCSR_EYE009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE009"
var_label(data$DXCCSR_EYE010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE010"
var_label(data$DXCCSR_EYE011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE011"
var_label(data$DXCCSR_EYE012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR EYE012"
var_label(data$DXCCSR_FAC001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC001"
var_label(data$DXCCSR_FAC002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC002"
var_label(data$DXCCSR_FAC003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC003"
var_label(data$DXCCSR_FAC004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC004"
var_label(data$DXCCSR_FAC005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC005"
var_label(data$DXCCSR_FAC006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC006"
var_label(data$DXCCSR_FAC007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC007"
var_label(data$DXCCSR_FAC008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC008"
var_label(data$DXCCSR_FAC009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC009"
var_label(data$DXCCSR_FAC010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC010"
var_label(data$DXCCSR_FAC011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC011"
var_label(data$DXCCSR_FAC012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC012"
var_label(data$DXCCSR_FAC013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC013"
var_label(data$DXCCSR_FAC014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC014"
var_label(data$DXCCSR_FAC015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC015"
var_label(data$DXCCSR_FAC016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC016"
var_label(data$DXCCSR_FAC017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC017"
var_label(data$DXCCSR_FAC018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC018"
var_label(data$DXCCSR_FAC019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC019"
var_label(data$DXCCSR_FAC020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC020"
var_label(data$DXCCSR_FAC021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC021"
var_label(data$DXCCSR_FAC022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC022"
var_label(data$DXCCSR_FAC023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC023"
var_label(data$DXCCSR_FAC024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC024"
var_label(data$DXCCSR_FAC025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR FAC025"
var_label(data$DXCCSR_GEN001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN001"
var_label(data$DXCCSR_GEN002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN002"
var_label(data$DXCCSR_GEN003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN003"
var_label(data$DXCCSR_GEN004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN004"
var_label(data$DXCCSR_GEN005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN005"
var_label(data$DXCCSR_GEN006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN006"
var_label(data$DXCCSR_GEN007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN007"
var_label(data$DXCCSR_GEN008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN008"
var_label(data$DXCCSR_GEN009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN009"
var_label(data$DXCCSR_GEN010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN010"
var_label(data$DXCCSR_GEN011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN011"
var_label(data$DXCCSR_GEN012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN012"
var_label(data$DXCCSR_GEN013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN013"
var_label(data$DXCCSR_GEN014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN014"
var_label(data$DXCCSR_GEN015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN015"
var_label(data$DXCCSR_GEN016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN016"
var_label(data$DXCCSR_GEN017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN017"
var_label(data$DXCCSR_GEN018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN018"
var_label(data$DXCCSR_GEN019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN019"
var_label(data$DXCCSR_GEN020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN020"
var_label(data$DXCCSR_GEN021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN021"
var_label(data$DXCCSR_GEN022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN022"
var_label(data$DXCCSR_GEN023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN023"
var_label(data$DXCCSR_GEN024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN024"
var_label(data$DXCCSR_GEN025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN025"
var_label(data$DXCCSR_GEN026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR GEN026"
var_label(data$DXCCSR_INF001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF001"
var_label(data$DXCCSR_INF002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF002"
var_label(data$DXCCSR_INF003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF003"
var_label(data$DXCCSR_INF004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF004"
var_label(data$DXCCSR_INF005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF005"
var_label(data$DXCCSR_INF006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF006"
var_label(data$DXCCSR_INF007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF007"
var_label(data$DXCCSR_INF008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF008"
var_label(data$DXCCSR_INF009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF009"
var_label(data$DXCCSR_INF010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF010"
var_label(data$DXCCSR_INF011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF011"
var_label(data$DXCCSR_INF012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INF012"
var_label(data$DXCCSR_INJ001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ001"
var_label(data$DXCCSR_INJ002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ002"
var_label(data$DXCCSR_INJ003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ003"
var_label(data$DXCCSR_INJ004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ004"
var_label(data$DXCCSR_INJ005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ005"
var_label(data$DXCCSR_INJ006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ006"
var_label(data$DXCCSR_INJ007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ007"
var_label(data$DXCCSR_INJ008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ008"
var_label(data$DXCCSR_INJ009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ009"
var_label(data$DXCCSR_INJ010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ010"
var_label(data$DXCCSR_INJ011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ011"
var_label(data$DXCCSR_INJ012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ012"
var_label(data$DXCCSR_INJ013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ013"
var_label(data$DXCCSR_INJ014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ014"
var_label(data$DXCCSR_INJ015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ015"
var_label(data$DXCCSR_INJ016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ016"
var_label(data$DXCCSR_INJ017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ017"
var_label(data$DXCCSR_INJ018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ018"
var_label(data$DXCCSR_INJ019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ019"
var_label(data$DXCCSR_INJ020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ020"
var_label(data$DXCCSR_INJ021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ021"
var_label(data$DXCCSR_INJ022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ022"
var_label(data$DXCCSR_INJ023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ023"
var_label(data$DXCCSR_INJ024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ024"
var_label(data$DXCCSR_INJ025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ025"
var_label(data$DXCCSR_INJ026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ026"
var_label(data$DXCCSR_INJ027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ027"
var_label(data$DXCCSR_INJ028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ028"
var_label(data$DXCCSR_INJ029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ029"
var_label(data$DXCCSR_INJ030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ030"
var_label(data$DXCCSR_INJ031) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ031"
var_label(data$DXCCSR_INJ032) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ032"
var_label(data$DXCCSR_INJ033) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ033"
var_label(data$DXCCSR_INJ034) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ034"
var_label(data$DXCCSR_INJ035) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ035"
var_label(data$DXCCSR_INJ036) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ036"
var_label(data$DXCCSR_INJ037) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ037"
var_label(data$DXCCSR_INJ038) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ038"
var_label(data$DXCCSR_INJ039) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ039"
var_label(data$DXCCSR_INJ040) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ040"
var_label(data$DXCCSR_INJ041) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ041"
var_label(data$DXCCSR_INJ042) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ042"
var_label(data$DXCCSR_INJ043) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ043"
var_label(data$DXCCSR_INJ044) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ044"
var_label(data$DXCCSR_INJ045) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ045"
var_label(data$DXCCSR_INJ046) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ046"
var_label(data$DXCCSR_INJ047) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ047"
var_label(data$DXCCSR_INJ048) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ048"
var_label(data$DXCCSR_INJ049) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ049"
var_label(data$DXCCSR_INJ050) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ050"
var_label(data$DXCCSR_INJ051) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ051"
var_label(data$DXCCSR_INJ052) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ052"
var_label(data$DXCCSR_INJ053) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ053"
var_label(data$DXCCSR_INJ054) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ054"
var_label(data$DXCCSR_INJ055) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ055"
var_label(data$DXCCSR_INJ056) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ056"
var_label(data$DXCCSR_INJ057) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ057"
var_label(data$DXCCSR_INJ058) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ058"
var_label(data$DXCCSR_INJ059) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ059"
var_label(data$DXCCSR_INJ060) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ060"
var_label(data$DXCCSR_INJ061) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ061"
var_label(data$DXCCSR_INJ062) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ062"
var_label(data$DXCCSR_INJ063) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ063"
var_label(data$DXCCSR_INJ064) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ064"
var_label(data$DXCCSR_INJ065) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ065"
var_label(data$DXCCSR_INJ066) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ066"
var_label(data$DXCCSR_INJ067) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ067"
var_label(data$DXCCSR_INJ068) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ068"
var_label(data$DXCCSR_INJ069) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ069"
var_label(data$DXCCSR_INJ070) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ070"
var_label(data$DXCCSR_INJ071) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ071"
var_label(data$DXCCSR_INJ072) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ072"
var_label(data$DXCCSR_INJ073) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ073"
var_label(data$DXCCSR_INJ074) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ074"
var_label(data$DXCCSR_INJ075) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ075"
var_label(data$DXCCSR_INJ076) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR INJ076"
var_label(data$DXCCSR_MAL001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL001"
var_label(data$DXCCSR_MAL002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL002"
var_label(data$DXCCSR_MAL003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL003"
var_label(data$DXCCSR_MAL004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL004"
var_label(data$DXCCSR_MAL005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL005"
var_label(data$DXCCSR_MAL006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL006"
var_label(data$DXCCSR_MAL007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL007"
var_label(data$DXCCSR_MAL008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL008"
var_label(data$DXCCSR_MAL009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL009"
var_label(data$DXCCSR_MAL010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MAL010"
var_label(data$DXCCSR_MBD001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD001"
var_label(data$DXCCSR_MBD002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD002"
var_label(data$DXCCSR_MBD003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD003"
var_label(data$DXCCSR_MBD004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD004"
var_label(data$DXCCSR_MBD005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD005"
var_label(data$DXCCSR_MBD006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD006"
var_label(data$DXCCSR_MBD007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD007"
var_label(data$DXCCSR_MBD008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD008"
var_label(data$DXCCSR_MBD009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD009"
var_label(data$DXCCSR_MBD010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD010"
var_label(data$DXCCSR_MBD011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD011"
var_label(data$DXCCSR_MBD012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD012"
var_label(data$DXCCSR_MBD013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD013"
var_label(data$DXCCSR_MBD014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD014"
var_label(data$DXCCSR_MBD017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD017"
var_label(data$DXCCSR_MBD018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD018"
var_label(data$DXCCSR_MBD019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD019"
var_label(data$DXCCSR_MBD020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD020"
var_label(data$DXCCSR_MBD021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD021"
var_label(data$DXCCSR_MBD022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD022"
var_label(data$DXCCSR_MBD023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD023"
var_label(data$DXCCSR_MBD024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD024"
var_label(data$DXCCSR_MBD025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD025"
var_label(data$DXCCSR_MBD026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD026"
var_label(data$DXCCSR_MBD027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD027"
var_label(data$DXCCSR_MBD028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD028"
var_label(data$DXCCSR_MBD029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD029"
var_label(data$DXCCSR_MBD030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD030"
var_label(data$DXCCSR_MBD031) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD031"
var_label(data$DXCCSR_MBD032) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD032"
var_label(data$DXCCSR_MBD033) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD033"
var_label(data$DXCCSR_MBD034) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MBD034"
var_label(data$DXCCSR_MUS001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS001"
var_label(data$DXCCSR_MUS002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS002"
var_label(data$DXCCSR_MUS003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS003"
var_label(data$DXCCSR_MUS004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS004"
var_label(data$DXCCSR_MUS005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS005"
var_label(data$DXCCSR_MUS006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS006"
var_label(data$DXCCSR_MUS007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS007"
var_label(data$DXCCSR_MUS008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS008"
var_label(data$DXCCSR_MUS009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS009"
var_label(data$DXCCSR_MUS010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS010"
var_label(data$DXCCSR_MUS011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS011"
var_label(data$DXCCSR_MUS012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS012"
var_label(data$DXCCSR_MUS013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS013"
var_label(data$DXCCSR_MUS014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS014"
var_label(data$DXCCSR_MUS015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS015"
var_label(data$DXCCSR_MUS016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS016"
var_label(data$DXCCSR_MUS017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS017"
var_label(data$DXCCSR_MUS018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS018"
var_label(data$DXCCSR_MUS019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS019"
var_label(data$DXCCSR_MUS020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS020"
var_label(data$DXCCSR_MUS021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS021"
var_label(data$DXCCSR_MUS022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS022"
var_label(data$DXCCSR_MUS023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS023"
var_label(data$DXCCSR_MUS024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS024"
var_label(data$DXCCSR_MUS025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS025"
var_label(data$DXCCSR_MUS026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS026"
var_label(data$DXCCSR_MUS027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS027"
var_label(data$DXCCSR_MUS028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS028"
var_label(data$DXCCSR_MUS029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS029"
var_label(data$DXCCSR_MUS030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS030"
var_label(data$DXCCSR_MUS031) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS031"
var_label(data$DXCCSR_MUS032) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS032"
var_label(data$DXCCSR_MUS033) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS033"
var_label(data$DXCCSR_MUS034) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS034"
var_label(data$DXCCSR_MUS035) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS035"
var_label(data$DXCCSR_MUS036) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS036"
var_label(data$DXCCSR_MUS037) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS037"
var_label(data$DXCCSR_MUS038) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR MUS038"
var_label(data$DXCCSR_NEO001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO001"
var_label(data$DXCCSR_NEO002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO002"
var_label(data$DXCCSR_NEO003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO003"
var_label(data$DXCCSR_NEO004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO004"
var_label(data$DXCCSR_NEO005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO005"
var_label(data$DXCCSR_NEO006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO006"
var_label(data$DXCCSR_NEO007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO007"
var_label(data$DXCCSR_NEO008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO008"
var_label(data$DXCCSR_NEO009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO009"
var_label(data$DXCCSR_NEO010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO010"
var_label(data$DXCCSR_NEO011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO011"
var_label(data$DXCCSR_NEO012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO012"
var_label(data$DXCCSR_NEO013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO013"
var_label(data$DXCCSR_NEO014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO014"
var_label(data$DXCCSR_NEO015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO015"
var_label(data$DXCCSR_NEO016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO016"
var_label(data$DXCCSR_NEO017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO017"
var_label(data$DXCCSR_NEO018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO018"
var_label(data$DXCCSR_NEO019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO019"
var_label(data$DXCCSR_NEO020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO020"
var_label(data$DXCCSR_NEO021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO021"
var_label(data$DXCCSR_NEO022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO022"
var_label(data$DXCCSR_NEO023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO023"
var_label(data$DXCCSR_NEO024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO024"
var_label(data$DXCCSR_NEO025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO025"
var_label(data$DXCCSR_NEO026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO026"
var_label(data$DXCCSR_NEO027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO027"
var_label(data$DXCCSR_NEO028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO028"
var_label(data$DXCCSR_NEO029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO029"
var_label(data$DXCCSR_NEO030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO030"
var_label(data$DXCCSR_NEO031) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO031"
var_label(data$DXCCSR_NEO032) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO032"
var_label(data$DXCCSR_NEO033) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO033"
var_label(data$DXCCSR_NEO034) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO034"
var_label(data$DXCCSR_NEO035) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO035"
var_label(data$DXCCSR_NEO036) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO036"
var_label(data$DXCCSR_NEO037) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO037"
var_label(data$DXCCSR_NEO038) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO038"
var_label(data$DXCCSR_NEO039) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO039"
var_label(data$DXCCSR_NEO040) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO040"
var_label(data$DXCCSR_NEO041) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO041"
var_label(data$DXCCSR_NEO042) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO042"
var_label(data$DXCCSR_NEO043) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO043"
var_label(data$DXCCSR_NEO044) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO044"
var_label(data$DXCCSR_NEO045) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO045"
var_label(data$DXCCSR_NEO046) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO046"
var_label(data$DXCCSR_NEO047) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO047"
var_label(data$DXCCSR_NEO048) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO048"
var_label(data$DXCCSR_NEO049) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO049"
var_label(data$DXCCSR_NEO050) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO050"
var_label(data$DXCCSR_NEO051) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO051"
var_label(data$DXCCSR_NEO052) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO052"
var_label(data$DXCCSR_NEO053) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO053"
var_label(data$DXCCSR_NEO054) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO054"
var_label(data$DXCCSR_NEO055) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO055"
var_label(data$DXCCSR_NEO056) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO056"
var_label(data$DXCCSR_NEO057) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO057"
var_label(data$DXCCSR_NEO058) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO058"
var_label(data$DXCCSR_NEO059) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO059"
var_label(data$DXCCSR_NEO060) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO060"
var_label(data$DXCCSR_NEO061) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO061"
var_label(data$DXCCSR_NEO062) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO062"
var_label(data$DXCCSR_NEO063) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO063"
var_label(data$DXCCSR_NEO064) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO064"
var_label(data$DXCCSR_NEO065) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO065"
var_label(data$DXCCSR_NEO066) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO066"
var_label(data$DXCCSR_NEO067) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO067"
var_label(data$DXCCSR_NEO068) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO068"
var_label(data$DXCCSR_NEO069) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO069"
var_label(data$DXCCSR_NEO070) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO070"
var_label(data$DXCCSR_NEO071) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO071"
var_label(data$DXCCSR_NEO072) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO072"
var_label(data$DXCCSR_NEO073) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO073"
var_label(data$DXCCSR_NEO074) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NEO074"
var_label(data$DXCCSR_NVS001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS001"
var_label(data$DXCCSR_NVS002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS002"
var_label(data$DXCCSR_NVS003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS003"
var_label(data$DXCCSR_NVS004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS004"
var_label(data$DXCCSR_NVS005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS005"
var_label(data$DXCCSR_NVS006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS006"
var_label(data$DXCCSR_NVS007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS007"
var_label(data$DXCCSR_NVS008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS008"
var_label(data$DXCCSR_NVS009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS009"
var_label(data$DXCCSR_NVS010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS010"
var_label(data$DXCCSR_NVS011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS011"
var_label(data$DXCCSR_NVS012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS012"
var_label(data$DXCCSR_NVS013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS013"
var_label(data$DXCCSR_NVS014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS014"
var_label(data$DXCCSR_NVS015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS015"
var_label(data$DXCCSR_NVS016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS016"
var_label(data$DXCCSR_NVS017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS017"
var_label(data$DXCCSR_NVS018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS018"
var_label(data$DXCCSR_NVS019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS019"
var_label(data$DXCCSR_NVS020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS020"
var_label(data$DXCCSR_NVS021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS021"
var_label(data$DXCCSR_NVS022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR NVS022"
var_label(data$DXCCSR_PNL001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL001"
var_label(data$DXCCSR_PNL002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL002"
var_label(data$DXCCSR_PNL003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL003"
var_label(data$DXCCSR_PNL004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL004"
var_label(data$DXCCSR_PNL005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL005"
var_label(data$DXCCSR_PNL006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL006"
var_label(data$DXCCSR_PNL007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL007"
var_label(data$DXCCSR_PNL008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL008"
var_label(data$DXCCSR_PNL009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL009"
var_label(data$DXCCSR_PNL010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL010"
var_label(data$DXCCSR_PNL011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL011"
var_label(data$DXCCSR_PNL012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL012"
var_label(data$DXCCSR_PNL013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL013"
var_label(data$DXCCSR_PNL014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL014"
var_label(data$DXCCSR_PNL015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PNL015"
var_label(data$DXCCSR_PRG001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG001"
var_label(data$DXCCSR_PRG002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG002"
var_label(data$DXCCSR_PRG003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG003"
var_label(data$DXCCSR_PRG004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG004"
var_label(data$DXCCSR_PRG005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG005"
var_label(data$DXCCSR_PRG006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG006"
var_label(data$DXCCSR_PRG007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG007"
var_label(data$DXCCSR_PRG008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG008"
var_label(data$DXCCSR_PRG009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG009"
var_label(data$DXCCSR_PRG010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG010"
var_label(data$DXCCSR_PRG011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG011"
var_label(data$DXCCSR_PRG012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG012"
var_label(data$DXCCSR_PRG013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG013"
var_label(data$DXCCSR_PRG014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG014"
var_label(data$DXCCSR_PRG015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG015"
var_label(data$DXCCSR_PRG016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG016"
var_label(data$DXCCSR_PRG017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG017"
var_label(data$DXCCSR_PRG018) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG018"
var_label(data$DXCCSR_PRG019) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG019"
var_label(data$DXCCSR_PRG020) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG020"
var_label(data$DXCCSR_PRG021) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG021"
var_label(data$DXCCSR_PRG022) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG022"
var_label(data$DXCCSR_PRG023) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG023"
var_label(data$DXCCSR_PRG024) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG024"
var_label(data$DXCCSR_PRG025) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG025"
var_label(data$DXCCSR_PRG026) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG026"
var_label(data$DXCCSR_PRG027) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG027"
var_label(data$DXCCSR_PRG028) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG028"
var_label(data$DXCCSR_PRG029) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG029"
var_label(data$DXCCSR_PRG030) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR PRG030"
var_label(data$DXCCSR_RSP001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP001"
var_label(data$DXCCSR_RSP002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP002"
var_label(data$DXCCSR_RSP003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP003"
var_label(data$DXCCSR_RSP004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP004"
var_label(data$DXCCSR_RSP005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP005"
var_label(data$DXCCSR_RSP006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP006"
var_label(data$DXCCSR_RSP007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP007"
var_label(data$DXCCSR_RSP008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP008"
var_label(data$DXCCSR_RSP009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP009"
var_label(data$DXCCSR_RSP010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP010"
var_label(data$DXCCSR_RSP011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP011"
var_label(data$DXCCSR_RSP012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP012"
var_label(data$DXCCSR_RSP013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP013"
var_label(data$DXCCSR_RSP014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP014"
var_label(data$DXCCSR_RSP015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP015"
var_label(data$DXCCSR_RSP016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP016"
var_label(data$DXCCSR_RSP017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR RSP017"
var_label(data$DXCCSR_SKN001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN001"
var_label(data$DXCCSR_SKN002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN002"
var_label(data$DXCCSR_SKN003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN003"
var_label(data$DXCCSR_SKN004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN004"
var_label(data$DXCCSR_SKN005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN005"
var_label(data$DXCCSR_SKN006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN006"
var_label(data$DXCCSR_SKN007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SKN007"
var_label(data$DXCCSR_SYM001) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM001"
var_label(data$DXCCSR_SYM002) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM002"
var_label(data$DXCCSR_SYM003) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM003"
var_label(data$DXCCSR_SYM004) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM004"
var_label(data$DXCCSR_SYM005) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM005"
var_label(data$DXCCSR_SYM006) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM006"
var_label(data$DXCCSR_SYM007) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM007"
var_label(data$DXCCSR_SYM008) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM008"
var_label(data$DXCCSR_SYM009) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM009"
var_label(data$DXCCSR_SYM010) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM010"
var_label(data$DXCCSR_SYM011) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM011"
var_label(data$DXCCSR_SYM012) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM012"
var_label(data$DXCCSR_SYM013) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM013"
var_label(data$DXCCSR_SYM014) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM014"
var_label(data$DXCCSR_SYM015) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM015"
var_label(data$DXCCSR_SYM016) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM016"
var_label(data$DXCCSR_SYM017) <- "Indication that at least one ICD-10-CM diagnosis on the record is included in CCSR SYM017"
var_label(data$DXCCSR_DEFAULT_DX1) <- "Default CCSR for principal/first-listed ICD-10-CM diagnosis"
var_label(data$DXCCSR_VERSION) <- "Version of CCSR for ICD-10-CM diagnoses"

# Convert special values to NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2018_DX_PR_GRPS.parquet")
