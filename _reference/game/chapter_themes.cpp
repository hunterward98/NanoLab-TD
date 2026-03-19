#include "chapter_themes.h"

static const ChapterTheme THEMES[NUM_CHAPTER_THEMES] = {
    // Ch1: Clean Lab — sterile white-blue, pristine
    {"Clean Lab",
     "ch1_floor_0", "ch1_floor_1", "ch1_path", "ch1_blocked",
     Color(38, 42, 52), Color(42, 46, 56), Color(55, 65, 80),
     Color(28, 30, 38), Color(48, 52, 62), Color(80, 100, 130, 180)},

    // Ch2: Culture Lab — warm amber-brown, organic
    {"Culture Lab",
     "ch2_floor_0", "ch2_floor_1", "ch2_path", "ch2_blocked",
     Color(42, 36, 30), Color(46, 40, 34), Color(65, 55, 45),
     Color(32, 26, 22), Color(52, 46, 38), Color(100, 85, 60, 180)},

    // Ch3: Biohazard Wing — olive-yellow, warning
    {"Biohazard Wing",
     "ch3_floor_0", "ch3_floor_1", "ch3_path", "ch3_blocked",
     Color(38, 40, 30), Color(42, 44, 34), Color(60, 62, 45),
     Color(30, 30, 22), Color(48, 50, 38), Color(90, 90, 50, 180)},

    // Ch4: Containment Zone — deep purple-gray, heavy
    {"Containment Zone",
     "ch4_floor_0", "ch4_floor_1", "ch4_path", "ch4_blocked",
     Color(35, 30, 42), Color(38, 34, 46), Color(55, 48, 68),
     Color(26, 22, 32), Color(44, 40, 52), Color(90, 70, 110, 180)},

    // Ch5: Outbreak Ward — damaged red-brown, urgent
    {"Outbreak Ward",
     "ch5_floor_0", "ch5_floor_1", "ch5_path", "ch5_blocked",
     Color(42, 32, 30), Color(46, 36, 34), Color(65, 50, 48),
     Color(32, 24, 22), Color(52, 42, 40), Color(110, 70, 65, 180)},

    // Ch6: Core Facility — deep tech blue, glowing
    {"Core Facility",
     "ch6_floor_0", "ch6_floor_1", "ch6_path", "ch6_blocked",
     Color(25, 32, 48), Color(28, 36, 52), Color(40, 55, 80),
     Color(20, 24, 38), Color(35, 42, 58), Color(60, 100, 150, 180)},
};

const ChapterTheme& get_chapter_theme(i32 chapter) {
    if (chapter < 0) chapter = 0;
    if (chapter >= NUM_CHAPTER_THEMES) chapter = NUM_CHAPTER_THEMES - 1;
    return THEMES[chapter];
}

i32 get_level_chapter(i32 level_num) {
    if (level_num <= 0) return 0;
    return (level_num - 1) / 10;
}
