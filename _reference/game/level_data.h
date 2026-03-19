#pragma once
#include "components.h"

// ============================================================
// Chapter Definitions
// ============================================================
static constexpr i32 NUM_CHAPTERS = 6;

struct ChapterDef {
    const char* name;
    i32 first_level;
    i32 last_level;
};

inline const ChapterDef CHAPTERS[] = {
    { "Orientation",        1,  10 },
    { "Escalation",         11, 20 },
    { "Arms Race",          21, 30 },
    { "Critical Mass",      31, 40 },
    { "Containment Breach", 41, 50 },
    { "Pandemic Protocol",  51, 60 },
};

// ============================================================
// Chapter / tier reference:
//   Ch1 (L1-10):  Tier 1 — Rhinovirus, EColi, DustMite, CandidaYeast, PollenSpore, Staphylococcus
//   Ch2 (L11-20): Tier 1-2 — + Influenza, Salmonella, StrepChain, Aspergillus, Rotavirus, Giardia
//   Ch3 (L21-30): Tier 2-3 — + MRSA, Norovirus, Tuberculosis, Plasmodium, Hookworm, HPylori
//   Ch4 (L31-40): Tier 3-4 — + HIV, RabiesVirus, AnthraxSpore, CDifficile, Prion, NecrotizingFasciitis
//   Ch5 (L41-50): Tier 3-5 — + EbolaVirus, BubonicPlague, Smallpox, BiofilmColony, Superbug
//   Ch6 (L51-60): All      — + PandemicOmega, everything
// ============================================================

// Grid bounds: x in [0,25], y in [0,16]
// Alias for brevity
using WG = WaveGroup;
using ET = EnemyType;

inline LevelDef get_level(i32 level_num) {
    switch (level_num) {

    // ================================================================
    // CHAPTER 1: ORIENTATION (L1-10)
    // Simple single paths, Tier 1 enemies, 300-400 gold, 20 lives, 500 battery
    // ================================================================

    case 1: return {1, "First Contact", 300, 20, 500.0f, 0, {},
        // Single horizontal S-curve
        {{{ {0,3}, {6,3}, {6,8}, {18,8}, {18,13}, {25,13} }}},
        // 2 waves of basic Rhinovirus
        { {5.0f, {{ET::Rhinovirus, 5, 1.5f}}},
          {6.0f, {{ET::Rhinovirus, 8, 1.2f}}} }
    };

    case 2: return {2, "Petri Dish", 300, 20, 500.0f, 0, {},
        {{{ {0,8}, {7,8}, {7,3}, {18,3}, {18,8}, {25,8} }}},
        { {5.0f, {{ET::Rhinovirus, 6, 1.4f}}},
          {5.0f, {{ET::EColi, 5, 1.5f}}},
          {6.0f, {{ET::Rhinovirus, 4, 1.2f}, {ET::EColi, 4, 1.2f}}} }
    };

    case 3: return {3, "Dust Storm", 300, 20, 500.0f, 0, {},
        {{{ {0,14}, {8,14}, {8,8}, {17,8}, {17,2}, {25,2} }}},
        { {4.0f, {{ET::DustMite, 8, 1.0f}}},
          {5.0f, {{ET::DustMite, 6, 0.8f}, {ET::Rhinovirus, 4, 1.2f}}},
          {5.0f, {{ET::DustMite, 10, 0.7f}}} }
    };

    case 4: return {4, "Culture Medium", 320, 20, 500.0f, 0, {},
        // L-shape path
        {{{ {0,2}, {12,2}, {12,14}, {25,14} }}},
        { {5.0f, {{ET::EColi, 6, 1.3f}}},
          {5.0f, {{ET::CandidaYeast, 4, 2.0f}}},
          {6.0f, {{ET::EColi, 5, 1.0f}, {ET::Rhinovirus, 5, 1.0f}}} }
    };

    case 5: return {5, "Allergen Alert", 320, 20, 500.0f, 0, {},
        {{{ {0,8}, {5,8}, {5,2}, {13,2}, {13,14}, {20,14}, {20,8}, {25,8} }}},
        { {4.0f, {{ET::PollenSpore, 6, 1.2f}}},
          {5.0f, {{ET::DustMite, 8, 0.9f}}},
          {5.0f, {{ET::PollenSpore, 5, 1.0f}, {ET::Rhinovirus, 5, 1.0f}}} }
    };

    case 6: return {6, "Bacterial Basics", 340, 20, 500.0f, 0, {},
        {{{ {0,12}, {6,12}, {6,5}, {19,5}, {19,12}, {25,12} }}},
        { {4.0f, {{ET::Staphylococcus, 5, 1.5f}}},
          {5.0f, {{ET::EColi, 6, 1.2f}, {ET::Staphylococcus, 3, 1.5f}}},
          {5.0f, {{ET::Staphylococcus, 8, 1.0f}}} }
    };

    case 7: return {7, "Spore Cloud", 340, 20, 500.0f, 0, {},
        {{{ {0,1}, {10,1}, {10,8}, {3,8}, {3,15}, {25,15} }}},
        { {4.0f, {{ET::PollenSpore, 8, 1.0f}}},
          {5.0f, {{ET::CandidaYeast, 5, 1.8f}}},
          {5.0f, {{ET::PollenSpore, 6, 0.8f}, {ET::DustMite, 6, 0.8f}}},
          {6.0f, {{ET::CandidaYeast, 6, 1.5f}, {ET::Rhinovirus, 4, 1.0f}}} }
    };

    case 8: return {8, "Mixed Culture", 360, 20, 500.0f, 0, {{24,1}},
        {{{ {0,8}, {4,8}, {4,2}, {12,2}, {12,14}, {20,14}, {20,8}, {25,8} }}},
        { {4.0f, {{ET::Rhinovirus, 6, 1.2f}, {ET::EColi, 4, 1.4f}}},
          {5.0f, {{ET::Staphylococcus, 6, 1.2f}, {ET::DustMite, 6, 0.8f}}},
          {5.0f, {{ET::CandidaYeast, 5, 1.5f}, {ET::PollenSpore, 5, 1.0f}}},
          {6.0f, {{ET::Rhinovirus, 8, 0.8f}, {ET::EColi, 6, 1.0f}}} }
    };

    case 9: return {9, "Contamination", 380, 20, 500.0f, 0, {{1,14}, {2,2}},
        {{{ {0,4}, {8,4}, {8,12}, {17,12}, {17,4}, {25,4} }}},
        { {4.0f, {{ET::EColi, 8, 1.0f}}},
          {4.0f, {{ET::Staphylococcus, 6, 1.2f}, {ET::CandidaYeast, 3, 2.0f}}},
          {5.0f, {{ET::DustMite, 12, 0.6f}}},
          {5.0f, {{ET::Rhinovirus, 6, 0.8f}, {ET::EColi, 6, 0.8f}, {ET::Staphylococcus, 4, 1.0f}}} }
    };

    case 10: return {10, "Orientation Exam", 400, 20, 500.0f, 0, {{2,1}, {24,1}, {23,15}},
        {{{ {0,8}, {6,8}, {6,2}, {13,2}, {13,14}, {20,14}, {20,6}, {25,6} }}},
        { {3.0f, {{ET::DustMite, 10, 0.7f}}},
          {4.0f, {{ET::EColi, 8, 1.0f}, {ET::Rhinovirus, 8, 1.0f}}},
          {4.0f, {{ET::CandidaYeast, 6, 1.5f}, {ET::Staphylococcus, 6, 1.2f}}},
          {5.0f, {{ET::PollenSpore, 8, 0.8f}, {ET::EColi, 8, 0.8f}}},
          {5.0f, {{ET::Staphylococcus, 10, 0.8f}, {ET::CandidaYeast, 5, 1.2f}, {ET::Rhinovirus, 5, 0.7f}}} }
    };

    // ================================================================
    // CHAPTER 2: ESCALATION (L11-20)
    // Curved paths with more turns, Tier 1-2 enemies, 350-500 gold,
    // 18-20 lives, 500-600 battery
    // ================================================================

    case 11: return {11, "Viral Load", 350, 20, 500.0f, 1, {{3,1}, {4,4}, {9,9}},
        {{{ {0,2}, {5,2}, {5,8}, {10,8}, {10,2}, {16,2}, {16,14}, {25,14} }}},
        { {4.0f, {{ET::Influenza, 4, 1.8f}}},
          {5.0f, {{ET::Rhinovirus, 8, 1.0f}, {ET::Influenza, 3, 1.8f}}},
          {5.0f, {{ET::Influenza, 6, 1.4f}}},
          {6.0f, {{ET::Influenza, 5, 1.2f}, {ET::EColi, 6, 1.0f}}} }
    };

    case 12: return {12, "Salmonella Surge", 360, 20, 520.0f, 1, {{21,1}, {19,4}, {22,12}, {19,7}},
        {{{ {0,14}, {7,14}, {7,8}, {14,8}, {14,2}, {21,2}, {21,14}, {25,14} }}},
        { {4.0f, {{ET::Salmonella, 4, 1.6f}}},
          {5.0f, {{ET::EColi, 8, 1.0f}, {ET::Salmonella, 3, 1.6f}}},
          {5.0f, {{ET::Salmonella, 6, 1.3f}, {ET::Staphylococcus, 4, 1.2f}}},
          {5.0f, {{ET::Salmonella, 5, 1.0f}, {ET::Influenza, 4, 1.4f}}} }
    };

    case 13: return {13, "Chain Reaction", 370, 20, 520.0f, 1, {{9,8}, {20,5}, {2,13}, {7,12}, {15,6}},
        {{{ {0,8}, {4,8}, {4,3}, {10,3}, {10,13}, {16,13}, {16,3}, {22,3}, {22,8}, {25,8} }}},
        { {4.0f, {{ET::StrepChain, 6, 1.0f}}},
          {5.0f, {{ET::StrepChain, 8, 0.8f}}},
          {5.0f, {{ET::StrepChain, 6, 0.8f}, {ET::Rhinovirus, 6, 1.0f}}},
          {5.0f, {{ET::StrepChain, 10, 0.6f}, {ET::EColi, 5, 1.0f}}},
          {6.0f, {{ET::StrepChain, 12, 0.5f}}} }
    };

    case 14: return {14, "Fungal Bloom", 380, 19, 540.0f, 1, {{10,3}, {8,13}, {12,2}, {4,7}, {5,6}, {13,10}},
        {{{ {0,4}, {8,4}, {8,12}, {16,12}, {16,4}, {25,4} }}},
        { {4.0f, {{ET::Aspergillus, 3, 2.0f}}},
          {5.0f, {{ET::CandidaYeast, 5, 1.5f}, {ET::Aspergillus, 3, 2.0f}}},
          {5.0f, {{ET::Aspergillus, 5, 1.6f}, {ET::PollenSpore, 6, 1.0f}}},
          {5.0f, {{ET::Aspergillus, 4, 1.4f}, {ET::CandidaYeast, 4, 1.4f}}},
          {6.0f, {{ET::Aspergillus, 6, 1.2f}, {ET::Influenza, 3, 1.4f}}} }
    };

    case 15: return {15, "Spinning Wheels", 400, 19, 540.0f, 1, {{10,13}, {3,12}, {16,9}, {5,15}, {14,2}, {19,5}, {22,10}},
        {{{ {0,8}, {3,8}, {3,2}, {9,2}, {9,14}, {15,14}, {15,2}, {21,2}, {21,8}, {25,8} }}},
        { {4.0f, {{ET::Rotavirus, 4, 1.5f}}},
          {5.0f, {{ET::Rotavirus, 5, 1.3f}, {ET::DustMite, 8, 0.7f}}},
          {5.0f, {{ET::Rotavirus, 6, 1.0f}, {ET::Rhinovirus, 8, 0.8f}}},
          {5.0f, {{ET::Rotavirus, 4, 1.2f}, {ET::Influenza, 4, 1.4f}, {ET::StrepChain, 4, 1.0f}}},
          {6.0f, {{ET::Rotavirus, 8, 0.8f}, {ET::Salmonella, 4, 1.2f}}} }
    };

    case 16: return {16, "Armored Advance", 420, 19, 560.0f, 1, {{13,10}, {8,12}, {4,1}, {23,4}, {11,2}, {9,14}, {5,7}, {10,8}},
        {{{ {0,14}, {6,14}, {6,8}, {12,8}, {12,2}, {20,2}, {20,14}, {25,14} }}},
        { {4.0f, {{ET::Giardia, 3, 2.0f}}},
          {4.0f, {{ET::Staphylococcus, 8, 1.0f}, {ET::Giardia, 2, 2.0f}}},
          {5.0f, {{ET::Giardia, 4, 1.8f}, {ET::EColi, 6, 1.0f}}},
          {5.0f, {{ET::Giardia, 5, 1.5f}, {ET::Salmonella, 4, 1.2f}}},
          {5.0f, {{ET::Giardia, 4, 1.4f}, {ET::Influenza, 5, 1.2f}}},
          {6.0f, {{ET::Giardia, 6, 1.2f}, {ET::Staphylococcus, 6, 1.0f}}} }
    };

    case 17: return {17, "Toxic Trails", 440, 18, 560.0f, 1, {{22,14}, {13,3}, {13,6}, {8,11}, {10,12}, {23,11}, {4,10}, {22,3}},
        {{{ {0,2}, {7,2}, {7,10}, {14,10}, {14,2}, {21,2}, {21,14}, {25,14} }}},
        { {4.0f, {{ET::Salmonella, 5, 1.4f}}},
          {4.0f, {{ET::Salmonella, 4, 1.2f}, {ET::Rotavirus, 4, 1.2f}}},
          {5.0f, {{ET::Salmonella, 6, 1.0f}, {ET::Influenza, 4, 1.4f}}},
          {5.0f, {{ET::StrepChain, 10, 0.6f}, {ET::Salmonella, 4, 1.2f}}},
          {5.0f, {{ET::Salmonella, 6, 0.8f}, {ET::Aspergillus, 4, 1.4f}}},
          {6.0f, {{ET::Salmonella, 8, 0.8f}, {ET::Giardia, 3, 1.6f}}} }
    };

    case 18: return {18, "Contagion", 460, 18, 580.0f, 1, {{19,12}, {9,3}, {16,7}, {10,15}, {22,12}, {19,4}, {23,6}, {3,4}},
        {{{ {0,8}, {4,8}, {4,2}, {10,2}, {10,14}, {18,14}, {18,4}, {25,4} }}},
        { {3.0f, {{ET::Influenza, 6, 1.2f}}},
          {4.0f, {{ET::Aspergillus, 4, 1.5f}, {ET::Rotavirus, 5, 1.2f}}},
          {4.0f, {{ET::StrepChain, 10, 0.6f}, {ET::CandidaYeast, 4, 1.5f}}},
          {5.0f, {{ET::Influenza, 8, 0.8f}, {ET::Salmonella, 5, 1.0f}}},
          {5.0f, {{ET::Giardia, 4, 1.4f}, {ET::Aspergillus, 4, 1.4f}}},
          {5.0f, {{ET::Rotavirus, 6, 0.8f}, {ET::StrepChain, 8, 0.6f}, {ET::Influenza, 4, 1.0f}}} }
    };

    case 19: return {19, "Outbreak Ward", 480, 18, 580.0f, 1, {{3,13}, {12,7}, {10,2}, {8,15}, {20,15}, {12,4}, {22,8}, {14,15}},
        {{{ {0,4}, {5,4}, {5,12}, {11,12}, {11,4}, {17,4}, {17,12}, {22,12}, {22,4}, {25,4} }}},
        { {3.0f, {{ET::Rhinovirus, 10, 0.7f}, {ET::DustMite, 10, 0.6f}}},
          {4.0f, {{ET::Influenza, 6, 1.0f}, {ET::Salmonella, 5, 1.2f}}},
          {4.0f, {{ET::Aspergillus, 5, 1.4f}, {ET::CandidaYeast, 6, 1.2f}}},
          {5.0f, {{ET::Rotavirus, 6, 1.0f}, {ET::StrepChain, 8, 0.7f}}},
          {5.0f, {{ET::Giardia, 4, 1.4f}, {ET::Influenza, 6, 0.8f}}},
          {5.0f, {{ET::Salmonella, 6, 0.8f}, {ET::Aspergillus, 4, 1.2f}, {ET::Rotavirus, 4, 1.0f}}},
          {6.0f, {{ET::Giardia, 5, 1.2f}, {ET::Influenza, 8, 0.7f}}} }
    };

    case 20: return {20, "Escalation Finale", 500, 18, 600.0f, 1, {{22,8}, {6,5}, {6,4}, {19,9}, {10,12}, {20,7}, {13,4}},
        {{{ {0,8}, {3,8}, {3,2}, {8,2}, {8,14}, {14,14}, {14,2}, {20,2}, {20,14}, {25,14} }}},
        { {3.0f, {{ET::DustMite, 15, 0.5f}}},
          {4.0f, {{ET::Influenza, 8, 0.8f}, {ET::EColi, 8, 0.8f}}},
          {4.0f, {{ET::StrepChain, 12, 0.5f}, {ET::Salmonella, 6, 1.0f}}},
          {4.0f, {{ET::Aspergillus, 5, 1.2f}, {ET::Rotavirus, 5, 1.0f}}},
          {5.0f, {{ET::CandidaYeast, 8, 1.0f}, {ET::Giardia, 4, 1.4f}}},
          {5.0f, {{ET::Influenza, 6, 0.7f}, {ET::Salmonella, 6, 0.7f}, {ET::StrepChain, 8, 0.6f}}},
          {5.0f, {{ET::Aspergillus, 6, 1.0f}, {ET::Rotavirus, 6, 0.8f}, {ET::Giardia, 4, 1.0f}}},
          {6.0f, {{ET::Giardia, 6, 1.0f}, {ET::Influenza, 8, 0.6f}, {ET::Salmonella, 6, 0.6f}}} }
    };

    // ================================================================
    // CHAPTER 3: ARMS RACE (L21-30)
    // 2-path maps start, Tier 2-3 enemies, 400-600 gold,
    // 15-20 lives, 600-700 battery
    // ================================================================

    case 21: return {21, "Resistance", 400, 20, 600.0f, 2, {{6,9}, {17,2}, {3,14}, {5,3}, {22,3}, {23,7}},
        {{{ {0,4}, {6,4}, {6,12}, {18,12}, {18,4}, {25,4} }}},
        { {4.0f, {{ET::MRSA, 3, 2.0f}}},
          {5.0f, {{ET::Staphylococcus, 8, 1.0f}, {ET::MRSA, 2, 2.0f}}},
          {5.0f, {{ET::MRSA, 4, 1.6f}, {ET::Influenza, 5, 1.2f}}},
          {5.0f, {{ET::MRSA, 5, 1.4f}, {ET::Giardia, 3, 1.6f}}},
          {6.0f, {{ET::MRSA, 6, 1.2f}, {ET::Salmonella, 6, 1.0f}}} }
    };

    case 22: return {22, "Stomach Bug", 420, 19, 600.0f, 2, {{21,2}, {14,7}, {21,8}, {18,5}, {19,14}, {2,11}, {5,11}},
        {{{ {0,8}, {5,8}, {5,2}, {13,2}, {13,14}, {20,14}, {20,8}, {25,8} }}},
        { {4.0f, {{ET::Norovirus, 5, 1.2f}}},
          {4.0f, {{ET::Norovirus, 6, 1.0f}, {ET::Rotavirus, 5, 1.0f}}},
          {5.0f, {{ET::Norovirus, 8, 0.8f}, {ET::StrepChain, 8, 0.6f}}},
          {5.0f, {{ET::Norovirus, 6, 0.8f}, {ET::MRSA, 3, 1.8f}}},
          {5.0f, {{ET::Norovirus, 8, 0.7f}, {ET::Influenza, 6, 0.8f}}},
          {6.0f, {{ET::Norovirus, 10, 0.6f}, {ET::MRSA, 4, 1.4f}}} }
    };

    case 23: return {23, "Slow Burn", 440, 19, 620.0f, 2, {{19,13}, {10,13}, {22,6}, {5,5}, {15,3}, {16,1}, {10,9}, {7,9}},
        {{{ {0,2}, {10,2}, {10,14}, {25,14} }}},
        { {4.0f, {{ET::Tuberculosis, 2, 3.0f}}},
          {5.0f, {{ET::Giardia, 4, 1.4f}, {ET::Tuberculosis, 1, 3.0f}}},
          {5.0f, {{ET::MRSA, 4, 1.4f}, {ET::Tuberculosis, 2, 2.5f}}},
          {5.0f, {{ET::Tuberculosis, 3, 2.0f}, {ET::Influenza, 6, 1.0f}}},
          {6.0f, {{ET::Tuberculosis, 3, 2.0f}, {ET::MRSA, 4, 1.2f}}},
          {6.0f, {{ET::Tuberculosis, 4, 1.8f}, {ET::Salmonella, 6, 0.8f}}} }
    };

    case 24: return {24, "Fork in the Road", 460, 18, 620.0f, 2, {{5,14}, {22,5}, {22,9}, {21,4}, {6,6}, {7,9}, {18,15}, {2,10}, {12,8}},
        // First 2-path level!
        {{{ {0,4}, {8,4}, {8,8}, {16,8}, {16,4}, {25,4} }},
         {{ {0,12}, {8,12}, {8,8}, {16,8}, {16,12}, {25,12} }}},
        { {4.0f, {{ET::Influenza, 6, 1.0f}, {ET::Salmonella, 6, 1.0f}}},
          {4.0f, {{ET::Norovirus, 5, 1.0f}, {ET::Rotavirus, 5, 1.0f}}},
          {5.0f, {{ET::MRSA, 3, 1.6f}, {ET::Aspergillus, 4, 1.4f}}},
          {5.0f, {{ET::StrepChain, 10, 0.5f}, {ET::Giardia, 3, 1.6f}}},
          {5.0f, {{ET::Norovirus, 6, 0.8f}, {ET::MRSA, 4, 1.2f}}},
          {6.0f, {{ET::Influenza, 8, 0.6f}, {ET::Salmonella, 6, 0.8f}, {ET::MRSA, 3, 1.4f}}} }
    };

    case 25: return {25, "Parasite Protocol", 480, 18, 640.0f, 2, {{2,2}, {13,15}, {11,4}, {3,4}, {20,2}, {4,12}, {17,14}, {4,13}, {19,13}, {6,3}},
        {{{ {0,8}, {4,8}, {4,2}, {12,2}, {12,14}, {20,14}, {20,8}, {25,8} }}},
        { {4.0f, {{ET::Plasmodium, 4, 1.6f}}},
          {4.0f, {{ET::Plasmodium, 3, 1.6f}, {ET::Hookworm, 3, 1.8f}}},
          {5.0f, {{ET::Hookworm, 5, 1.4f}, {ET::MRSA, 3, 1.6f}}},
          {5.0f, {{ET::Plasmodium, 5, 1.2f}, {ET::Norovirus, 5, 0.8f}}},
          {5.0f, {{ET::Hookworm, 4, 1.2f}, {ET::Plasmodium, 4, 1.2f}, {ET::Giardia, 3, 1.4f}}},
          {6.0f, {{ET::Plasmodium, 6, 1.0f}, {ET::Hookworm, 5, 1.0f}}} }
    };

    case 26: return {26, "Ulcer Alley", 500, 17, 640.0f, 2, {{23,8}, {19,3}, {10,9}, {21,7}, {8,15}, {19,13}, {8,12}, {11,7}, {23,11}, {13,8}, {18,8}},
        {{{ {0,3}, {6,3}, {6,13}, {13,13}, {13,3}, {19,3}, {19,13}, {25,13} }}},
        { {4.0f, {{ET::HPylori, 5, 1.4f}}},
          {4.0f, {{ET::HPylori, 4, 1.2f}, {ET::Salmonella, 5, 1.0f}}},
          {5.0f, {{ET::HPylori, 6, 1.0f}, {ET::MRSA, 3, 1.6f}}},
          {5.0f, {{ET::Tuberculosis, 2, 2.5f}, {ET::HPylori, 4, 1.2f}}},
          {5.0f, {{ET::HPylori, 5, 1.0f}, {ET::Hookworm, 4, 1.2f}, {ET::Plasmodium, 3, 1.4f}}},
          {6.0f, {{ET::HPylori, 8, 0.8f}, {ET::MRSA, 4, 1.0f}}},
          {6.0f, {{ET::Tuberculosis, 3, 2.0f}, {ET::HPylori, 5, 0.8f}}} }
    };

    case 27: return {27, "Twin Channels", 520, 17, 660.0f, 2, {{5,4}, {9,2}, {12,1}, {20,9}, {9,10}, {9,1}, {4,12}, {22,1}, {3,14}, {12,2}, {18,4}},
        // 2-path map with crossing
        {{{ {0,3}, {10,3}, {10,8}, {20,8}, {20,3}, {25,3} }},
         {{ {0,13}, {10,13}, {10,8}, {20,8}, {20,13}, {25,13} }}},
        { {3.0f, {{ET::Influenza, 8, 0.8f}}},
          {4.0f, {{ET::MRSA, 3, 1.6f}, {ET::Norovirus, 5, 1.0f}}},
          {4.0f, {{ET::Plasmodium, 4, 1.4f}, {ET::Hookworm, 4, 1.4f}}},
          {5.0f, {{ET::StrepChain, 12, 0.5f}, {ET::Tuberculosis, 2, 2.5f}}},
          {5.0f, {{ET::HPylori, 5, 1.0f}, {ET::MRSA, 4, 1.2f}}},
          {5.0f, {{ET::Norovirus, 8, 0.6f}, {ET::Plasmodium, 4, 1.0f}}},
          {6.0f, {{ET::Tuberculosis, 3, 1.8f}, {ET::MRSA, 5, 1.0f}, {ET::Hookworm, 4, 1.0f}}} }
    };

    case 28: return {28, "Regen Ward", 540, 16, 660.0f, 2, {{10,11}, {17,4}, {19,3}, {20,10}, {17,13}, {15,4}, {5,2}, {23,7}, {13,7}, {15,8}, {3,11}},
        {{{ {0,8}, {5,8}, {5,2}, {11,2}, {11,14}, {17,14}, {17,6}, {25,6} }}},
        { {3.0f, {{ET::Hookworm, 5, 1.4f}}},
          {4.0f, {{ET::Hookworm, 4, 1.2f}, {ET::Giardia, 4, 1.4f}}},
          {4.0f, {{ET::MRSA, 5, 1.2f}, {ET::Hookworm, 4, 1.0f}}},
          {5.0f, {{ET::Hookworm, 6, 1.0f}, {ET::Plasmodium, 4, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 3, 2.0f}, {ET::Hookworm, 5, 1.0f}}},
          {5.0f, {{ET::HPylori, 6, 0.8f}, {ET::Hookworm, 5, 0.8f}, {ET::MRSA, 3, 1.2f}}},
          {6.0f, {{ET::Hookworm, 8, 0.8f}, {ET::Plasmodium, 5, 1.0f}, {ET::Tuberculosis, 2, 2.0f}}} }
    };

    case 29: return {29, "Arms Race", 560, 16, 680.0f, 2, {{22,11}, {5,1}, {14,12}, {12,13}, {5,4}, {8,4}, {19,8}, {6,7}, {7,5}, {16,4}, {4,8}, {19,2}},
        // 2 paths, convergent
        {{{ {0,2}, {7,2}, {7,8}, {18,8}, {18,2}, {25,2} }},
         {{ {0,14}, {7,14}, {7,8}, {18,8}, {18,14}, {25,14} }}},
        { {3.0f, {{ET::Norovirus, 8, 0.8f}, {ET::Rotavirus, 6, 1.0f}}},
          {4.0f, {{ET::MRSA, 4, 1.4f}, {ET::Plasmodium, 4, 1.4f}}},
          {4.0f, {{ET::Tuberculosis, 2, 2.5f}, {ET::HPylori, 5, 1.0f}}},
          {5.0f, {{ET::Hookworm, 5, 1.0f}, {ET::MRSA, 5, 1.0f}, {ET::Norovirus, 5, 0.8f}}},
          {5.0f, {{ET::Plasmodium, 6, 1.0f}, {ET::Aspergillus, 5, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 3, 1.8f}, {ET::Giardia, 5, 1.0f}, {ET::HPylori, 5, 0.8f}}},
          {6.0f, {{ET::MRSA, 6, 0.8f}, {ET::Hookworm, 6, 0.8f}, {ET::Plasmodium, 5, 0.8f}}},
          {6.0f, {{ET::Tuberculosis, 4, 1.5f}, {ET::MRSA, 6, 0.8f}}} }
    };

    case 30: return {30, "Research Gauntlet", 600, 15, 700.0f, 2, {{3,11}, {19,14}, {2,2}, {9,3}, {15,8}, {17,4}, {14,15}, {3,3}, {14,1}, {14,5}, {16,5}, {15,12}},
        {{{ {0,4}, {5,4}, {5,12}, {10,12}, {10,4}, {16,4}, {16,12}, {22,12}, {22,4}, {25,4} }},
         {{ {0,12}, {5,12}, {5,4}, {10,4}, {10,12}, {16,12}, {16,4}, {22,4}, {22,12}, {25,12} }}},
        { {3.0f, {{ET::DustMite, 20, 0.4f}}},
          {3.0f, {{ET::MRSA, 5, 1.2f}, {ET::Norovirus, 6, 1.0f}}},
          {4.0f, {{ET::Tuberculosis, 3, 2.0f}, {ET::Plasmodium, 5, 1.2f}}},
          {4.0f, {{ET::Hookworm, 6, 1.0f}, {ET::HPylori, 6, 1.0f}}},
          {5.0f, {{ET::MRSA, 6, 0.8f}, {ET::Aspergillus, 5, 1.0f}, {ET::Giardia, 4, 1.2f}}},
          {5.0f, {{ET::Plasmodium, 6, 0.8f}, {ET::Tuberculosis, 3, 1.6f}, {ET::Norovirus, 8, 0.6f}}},
          {5.0f, {{ET::Hookworm, 6, 0.8f}, {ET::HPylori, 6, 0.8f}, {ET::MRSA, 5, 0.8f}}},
          {6.0f, {{ET::Tuberculosis, 4, 1.4f}, {ET::MRSA, 6, 0.6f}, {ET::Plasmodium, 5, 0.8f}, {ET::Hookworm, 5, 0.8f}}} }
    };

    // ================================================================
    // CHAPTER 4: CRITICAL MASS (L31-40)
    // Multi-path maps, Tier 3-4 enemies, 500-700 gold,
    // 12-18 lives, 700-800 battery
    // ================================================================

    case 31: return {31, "Immunodeficiency", 500, 18, 700.0f, 3, {{24,13}, {18,11}, {23,8}, {5,4}, {10,4}, {2,10}, {24,9}, {2,12}},
        {{{ {0,4}, {8,4}, {8,12}, {16,12}, {16,4}, {25,4} }},
         {{ {0,12}, {8,12}, {8,4}, {16,4}, {16,12}, {25,12} }}},
        { {3.0f, {{ET::HIV, 2, 2.5f}}},
          {4.0f, {{ET::MRSA, 5, 1.2f}, {ET::HIV, 2, 2.5f}}},
          {4.0f, {{ET::HIV, 3, 2.0f}, {ET::Plasmodium, 4, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 3, 1.8f}, {ET::HIV, 2, 2.0f}}},
          {5.0f, {{ET::HIV, 3, 1.8f}, {ET::Hookworm, 5, 1.0f}, {ET::MRSA, 4, 1.0f}}},
          {5.0f, {{ET::HIV, 4, 1.6f}, {ET::Norovirus, 6, 0.8f}}},
          {6.0f, {{ET::HIV, 4, 1.4f}, {ET::Tuberculosis, 3, 1.6f}, {ET::Plasmodium, 4, 1.0f}}} }
    };

    case 32: return {32, "Rabid Rush", 520, 17, 710.0f, 3, {{11,1}, {2,10}, {16,9}, {17,3}, {2,9}, {3,14}, {6,2}, {20,2}, {22,14}},
        {{{ {0,2}, {6,2}, {6,8}, {12,8}, {12,2}, {18,2}, {18,14}, {25,14} }}},
        { {3.0f, {{ET::RabiesVirus, 3, 1.8f}}},
          {4.0f, {{ET::RabiesVirus, 4, 1.4f}, {ET::Norovirus, 5, 1.0f}}},
          {4.0f, {{ET::RabiesVirus, 5, 1.2f}, {ET::Rotavirus, 6, 0.8f}}},
          {5.0f, {{ET::MRSA, 4, 1.2f}, {ET::RabiesVirus, 4, 1.2f}}},
          {5.0f, {{ET::RabiesVirus, 6, 1.0f}, {ET::HPylori, 5, 1.0f}}},
          {5.0f, {{ET::RabiesVirus, 5, 0.8f}, {ET::HIV, 2, 2.0f}}},
          {6.0f, {{ET::RabiesVirus, 8, 0.8f}, {ET::MRSA, 5, 0.8f}}} }
    };

    case 33: return {33, "Spore Bomb", 540, 17, 720.0f, 3, {{8,7}, {4,15}, {19,4}, {19,10}, {2,10}, {3,7}, {22,10}, {19,9}, {11,15}, {9,4}},
        {{{ {0,8}, {4,8}, {4,3}, {10,3}, {10,13}, {17,13}, {17,3}, {22,3}, {22,8}, {25,8} }}},
        { {3.0f, {{ET::AnthraxSpore, 2, 3.0f}}},
          {4.0f, {{ET::Aspergillus, 5, 1.2f}, {ET::AnthraxSpore, 2, 2.5f}}},
          {4.0f, {{ET::AnthraxSpore, 3, 2.0f}, {ET::MRSA, 4, 1.2f}}},
          {5.0f, {{ET::AnthraxSpore, 3, 1.8f}, {ET::Plasmodium, 4, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 3, 1.8f}, {ET::AnthraxSpore, 2, 2.0f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 1.6f}, {ET::HIV, 2, 2.0f}, {ET::Hookworm, 4, 1.0f}}},
          {6.0f, {{ET::AnthraxSpore, 4, 1.4f}, {ET::MRSA, 6, 0.8f}}},
          {6.0f, {{ET::AnthraxSpore, 5, 1.2f}, {ET::Tuberculosis, 3, 1.6f}}} }
    };

    case 34: return {34, "Gut Reaction", 560, 16, 730.0f, 3, {{22,12}, {11,4}, {9,7}, {5,11}, {21,5}, {15,6}, {3,1}, {15,10}, {19,2}, {3,9}, {7,9}},
        // 2 paths
        {{{ {0,3}, {7,3}, {7,8}, {14,8}, {14,3}, {25,3} }},
         {{ {0,13}, {7,13}, {7,8}, {14,8}, {14,13}, {25,13} }}},
        { {3.0f, {{ET::CDifficile, 3, 2.0f}}},
          {4.0f, {{ET::CDifficile, 4, 1.6f}, {ET::Salmonella, 6, 1.0f}}},
          {4.0f, {{ET::HPylori, 5, 1.0f}, {ET::CDifficile, 3, 1.6f}}},
          {5.0f, {{ET::CDifficile, 4, 1.4f}, {ET::MRSA, 4, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 2, 2.0f}, {ET::CDifficile, 4, 1.2f}}},
          {5.0f, {{ET::CDifficile, 5, 1.0f}, {ET::Hookworm, 5, 1.0f}, {ET::Plasmodium, 3, 1.2f}}},
          {6.0f, {{ET::CDifficile, 5, 1.0f}, {ET::HIV, 2, 1.8f}, {ET::RabiesVirus, 3, 1.4f}}},
          {6.0f, {{ET::CDifficile, 6, 0.8f}, {ET::AnthraxSpore, 3, 1.6f}}} }
    };

    case 35: return {35, "Misfolded", 580, 16, 740.0f, 3, {{9,3}, {12,15}, {3,15}, {8,6}, {10,3}, {15,14}, {18,12}, {10,10}, {21,9}, {1,11}, {18,5}, {22,2}},
        {{{ {0,8}, {6,8}, {6,2}, {13,2}, {13,14}, {20,14}, {20,8}, {25,8} }}},
        { {3.0f, {{ET::Prion, 2, 2.5f}}},
          {4.0f, {{ET::MRSA, 5, 1.0f}, {ET::Prion, 2, 2.5f}}},
          {4.0f, {{ET::Prion, 3, 2.0f}, {ET::Plasmodium, 4, 1.2f}}},
          {5.0f, {{ET::HIV, 3, 1.8f}, {ET::Prion, 2, 2.0f}}},
          {5.0f, {{ET::Prion, 3, 1.8f}, {ET::Hookworm, 5, 1.0f}}},
          {5.0f, {{ET::Prion, 3, 1.6f}, {ET::RabiesVirus, 4, 1.2f}, {ET::CDifficile, 3, 1.4f}}},
          {6.0f, {{ET::Prion, 4, 1.4f}, {ET::MRSA, 5, 0.8f}}},
          {6.0f, {{ET::Prion, 4, 1.2f}, {ET::Tuberculosis, 3, 1.6f}, {ET::AnthraxSpore, 2, 2.0f}}} }
    };

    case 36: return {36, "Flesh Eater", 600, 15, 750.0f, 3, {{5,5}, {4,15}, {4,12}, {18,3}, {9,5}, {20,4}, {23,6}, {7,11}, {21,14}, {9,9}, {16,5}, {2,2}, {21,7}},
        // 3 paths converging
        {{{ {0,2}, {8,2}, {8,8}, {18,8}, {25,8} }},
         {{ {0,8}, {8,8}, {18,8}, {25,8} }},
         {{ {0,14}, {8,14}, {8,8}, {18,8}, {25,8} }}},
        { {3.0f, {{ET::NecrotizingFasciitis, 2, 2.5f}}},
          {4.0f, {{ET::NecrotizingFasciitis, 3, 2.0f}, {ET::MRSA, 4, 1.2f}}},
          {4.0f, {{ET::Norovirus, 8, 0.6f}, {ET::NecrotizingFasciitis, 2, 2.0f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 3, 1.6f}, {ET::Plasmodium, 5, 1.0f}}},
          {5.0f, {{ET::HIV, 3, 1.8f}, {ET::NecrotizingFasciitis, 3, 1.6f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 4, 1.4f}, {ET::CDifficile, 4, 1.2f}, {ET::Prion, 2, 2.0f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 4, 1.2f}, {ET::AnthraxSpore, 3, 1.6f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 5, 1.0f}, {ET::HIV, 3, 1.4f}, {ET::RabiesVirus, 4, 1.0f}}} }
    };

    case 37: return {37, "Triple Threat", 620, 14, 760.0f, 3, {{9,1}, {1,6}, {5,11}, {9,3}, {24,8}, {18,12}, {14,9}, {1,2}, {3,15}, {23,15}, {5,9}, {2,14}, {12,10}, {18,3}},
        // 3 separate paths
        {{{ {0,2}, {8,2}, {16,2}, {25,2} }},
         {{ {0,8}, {8,8}, {16,8}, {25,8} }},
         {{ {0,14}, {8,14}, {16,14}, {25,14} }}},
        { {3.0f, {{ET::RabiesVirus, 6, 1.0f}, {ET::Norovirus, 6, 0.8f}}},
          {4.0f, {{ET::HIV, 3, 1.8f}, {ET::MRSA, 5, 1.0f}}},
          {4.0f, {{ET::Prion, 3, 1.8f}, {ET::CDifficile, 4, 1.2f}}},
          {5.0f, {{ET::AnthraxSpore, 3, 1.6f}, {ET::NecrotizingFasciitis, 3, 1.6f}}},
          {5.0f, {{ET::Tuberculosis, 3, 1.6f}, {ET::Plasmodium, 5, 1.0f}, {ET::Hookworm, 5, 1.0f}}},
          {5.0f, {{ET::RabiesVirus, 5, 0.8f}, {ET::HIV, 3, 1.4f}, {ET::CDifficile, 4, 1.0f}}},
          {6.0f, {{ET::Prion, 3, 1.4f}, {ET::MRSA, 6, 0.6f}, {ET::AnthraxSpore, 3, 1.4f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 4, 1.0f}, {ET::HIV, 4, 1.2f}, {ET::Tuberculosis, 3, 1.4f}}} }
    };

    case 38: return {38, "Critical Ward", 650, 14, 770.0f, 3, {{14,3}, {2,5}, {12,15}, {2,15}, {12,4}, {22,4}, {22,2}, {12,13}, {18,15}, {14,10}, {24,3}, {8,14}, {6,13}, {6,15}, {14,1}},
        {{{ {0,4}, {5,4}, {5,12}, {11,12}, {11,4}, {17,4}, {17,12}, {25,12} }},
         {{ {0,12}, {5,12}, {5,4}, {11,4}, {11,12}, {17,12}, {17,4}, {25,4} }}},
        { {3.0f, {{ET::MRSA, 6, 0.8f}, {ET::HPylori, 6, 0.8f}}},
          {4.0f, {{ET::HIV, 3, 1.6f}, {ET::CDifficile, 4, 1.2f}}},
          {4.0f, {{ET::RabiesVirus, 5, 1.0f}, {ET::Prion, 3, 1.6f}}},
          {4.0f, {{ET::AnthraxSpore, 3, 1.6f}, {ET::NecrotizingFasciitis, 3, 1.6f}}},
          {5.0f, {{ET::Plasmodium, 5, 0.8f}, {ET::Hookworm, 5, 0.8f}, {ET::Tuberculosis, 3, 1.4f}}},
          {5.0f, {{ET::HIV, 4, 1.2f}, {ET::CDifficile, 5, 1.0f}, {ET::MRSA, 5, 0.8f}}},
          {6.0f, {{ET::Prion, 4, 1.2f}, {ET::RabiesVirus, 5, 0.8f}, {ET::AnthraxSpore, 3, 1.4f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 5, 1.0f}, {ET::HIV, 4, 1.0f}, {ET::Tuberculosis, 3, 1.2f}}},
          {6.0f, {{ET::Prion, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}, {ET::AnthraxSpore, 4, 1.2f}}} }
    };

    case 39: return {39, "Biohazard", 680, 13, 780.0f, 3, {{6,12}, {11,13}, {14,13}, {22,14}, {24,13}, {8,5}, {6,13}, {23,2}, {13,14}, {2,14}, {16,4}, {7,14}, {15,6}, {10,14}, {8,4}, {1,11}},
        {{{ {0,2}, {6,2}, {6,8}, {12,8}, {12,2}, {18,2}, {18,14}, {25,14} }},
         {{ {0,14}, {6,14}, {6,8}, {12,8}, {12,14}, {18,14}, {18,2}, {25,2} }}},
        { {3.0f, {{ET::Norovirus, 10, 0.5f}, {ET::Rotavirus, 8, 0.6f}}},
          {3.0f, {{ET::MRSA, 6, 0.8f}, {ET::Plasmodium, 5, 1.0f}}},
          {4.0f, {{ET::HIV, 3, 1.4f}, {ET::RabiesVirus, 4, 1.0f}}},
          {4.0f, {{ET::AnthraxSpore, 3, 1.4f}, {ET::CDifficile, 5, 1.0f}}},
          {5.0f, {{ET::Prion, 3, 1.4f}, {ET::NecrotizingFasciitis, 4, 1.2f}}},
          {5.0f, {{ET::Tuberculosis, 4, 1.4f}, {ET::Hookworm, 5, 0.8f}, {ET::MRSA, 5, 0.8f}}},
          {5.0f, {{ET::HIV, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}, {ET::RabiesVirus, 5, 0.8f}}},
          {6.0f, {{ET::AnthraxSpore, 4, 1.2f}, {ET::NecrotizingFasciitis, 4, 1.0f}, {ET::Prion, 3, 1.2f}}},
          {6.0f, {{ET::HIV, 4, 0.8f}, {ET::Tuberculosis, 4, 1.2f}, {ET::CDifficile, 5, 0.8f}, {ET::MRSA, 6, 0.6f}}} }
    };

    case 40: return {40, "Critical Mass", 700, 12, 800.0f, 3, {{7,7}, {11,5}, {3,13}, {9,6}, {21,9}, {13,11}, {18,6}, {1,2}, {9,3}, {19,5}, {2,2}, {20,7}, {12,12}, {11,7}, {20,9}, {4,7}},
        // 3 paths, complex
        {{{ {0,2}, {5,2}, {5,8}, {13,8}, {13,2}, {25,2} }},
         {{ {0,8}, {5,8}, {13,8}, {20,8}, {25,8} }},
         {{ {0,14}, {5,14}, {5,8}, {13,8}, {13,14}, {25,14} }}},
        { {3.0f, {{ET::MRSA, 8, 0.6f}, {ET::Norovirus, 8, 0.6f}}},
          {3.0f, {{ET::HIV, 3, 1.4f}, {ET::RabiesVirus, 5, 1.0f}}},
          {4.0f, {{ET::AnthraxSpore, 3, 1.4f}, {ET::Prion, 3, 1.6f}}},
          {4.0f, {{ET::CDifficile, 6, 0.8f}, {ET::NecrotizingFasciitis, 4, 1.2f}}},
          {4.0f, {{ET::Tuberculosis, 4, 1.4f}, {ET::Plasmodium, 6, 0.8f}}},
          {5.0f, {{ET::HIV, 4, 1.0f}, {ET::Hookworm, 6, 0.8f}, {ET::MRSA, 6, 0.6f}}},
          {5.0f, {{ET::RabiesVirus, 6, 0.8f}, {ET::CDifficile, 5, 0.8f}, {ET::AnthraxSpore, 3, 1.2f}}},
          {5.0f, {{ET::Prion, 4, 1.2f}, {ET::NecrotizingFasciitis, 5, 1.0f}, {ET::Tuberculosis, 3, 1.4f}}},
          {6.0f, {{ET::HIV, 5, 0.8f}, {ET::AnthraxSpore, 4, 1.0f}, {ET::Prion, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 5, 0.8f}, {ET::Tuberculosis, 4, 1.0f}, {ET::RabiesVirus, 6, 0.6f}, {ET::MRSA, 8, 0.5f}}} }
    };

    // ================================================================
    // CHAPTER 5: CONTAINMENT BREACH (L41-50)
    // Complex multi-path layouts, Tier 3-5 enemies, 600-800 gold,
    // 10-15 lives, 800-1000 battery
    // ================================================================

    case 41: return {41, "Hemorrhagic Fever", 600, 15, 800.0f, 4, {{19,4}, {9,1}, {23,7}, {1,9}, {18,11}, {24,12}, {24,11}, {7,6}, {14,2}, {22,15}},
        {{{ {0,4}, {6,4}, {6,12}, {13,12}, {13,4}, {19,4}, {19,12}, {25,12} }},
         {{ {0,12}, {6,12}, {6,4}, {13,4}, {13,12}, {19,12}, {19,4}, {25,4} }}},
        { {3.0f, {{ET::EbolaVirus, 1, 3.0f}}},
          {4.0f, {{ET::MRSA, 6, 0.8f}, {ET::Plasmodium, 4, 1.0f}}},
          {4.0f, {{ET::EbolaVirus, 1, 3.0f}, {ET::HIV, 3, 1.4f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 4, 1.2f}, {ET::CDifficile, 4, 1.0f}}},
          {5.0f, {{ET::EbolaVirus, 2, 2.5f}, {ET::Prion, 3, 1.4f}}},
          {5.0f, {{ET::RabiesVirus, 5, 0.8f}, {ET::AnthraxSpore, 3, 1.2f}}},
          {6.0f, {{ET::EbolaVirus, 2, 2.0f}, {ET::HIV, 4, 1.0f}, {ET::MRSA, 6, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 2, 1.8f}, {ET::Tuberculosis, 3, 1.4f}, {ET::Hookworm, 5, 0.8f}}} }
    };

    case 42: return {42, "Black Death", 620, 15, 820.0f, 4, {{11,10}, {11,11}, {4,12}, {10,9}, {10,11}, {14,6}, {13,12}, {5,4}, {14,11}, {13,11}},
        {{{ {0,3}, {7,3}, {7,13}, {14,13}, {14,3}, {21,3}, {21,8}, {25,8} }},
         {{ {0,13}, {7,13}, {7,3}, {14,3}, {14,13}, {21,13}, {21,8}, {25,8} }}},
        { {3.0f, {{ET::BubonicPlague, 1, 3.0f}}},
          {4.0f, {{ET::Tuberculosis, 3, 1.4f}, {ET::MRSA, 5, 0.8f}}},
          {4.0f, {{ET::BubonicPlague, 1, 3.0f}, {ET::Plasmodium, 4, 1.0f}}},
          {5.0f, {{ET::CDifficile, 5, 0.8f}, {ET::HIV, 3, 1.2f}}},
          {5.0f, {{ET::BubonicPlague, 1, 3.0f}, {ET::AnthraxSpore, 3, 1.4f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 4, 1.0f}, {ET::RabiesVirus, 4, 1.0f}}},
          {6.0f, {{ET::BubonicPlague, 2, 2.5f}, {ET::Prion, 3, 1.2f}}},
          {6.0f, {{ET::BubonicPlague, 2, 2.0f}, {ET::EbolaVirus, 1, 3.0f}, {ET::MRSA, 6, 0.6f}}},
          {6.0f, {{ET::BubonicPlague, 2, 1.8f}, {ET::HIV, 4, 1.0f}, {ET::Tuberculosis, 3, 1.2f}}} }
    };

    case 43: return {43, "Pox Marks", 640, 14, 840.0f, 4, {{24,15}, {6,10}, {19,5}, {13,9}, {1,5}, {10,4}, {14,13}, {19,10}, {21,6}, {15,8}, {15,11}, {7,9}},
        {{{ {0,8}, {5,8}, {5,2}, {12,2}, {12,14}, {19,14}, {19,8}, {25,8} }}},
        { {3.0f, {{ET::Smallpox, 1, 3.0f}}},
          {4.0f, {{ET::Plasmodium, 5, 1.0f}, {ET::Hookworm, 5, 1.0f}}},
          {4.0f, {{ET::Smallpox, 1, 3.0f}, {ET::MRSA, 5, 0.8f}}},
          {5.0f, {{ET::HIV, 3, 1.2f}, {ET::NecrotizingFasciitis, 3, 1.4f}}},
          {5.0f, {{ET::Smallpox, 2, 2.5f}, {ET::CDifficile, 4, 1.0f}}},
          {5.0f, {{ET::AnthraxSpore, 3, 1.2f}, {ET::Prion, 3, 1.4f}}},
          {6.0f, {{ET::Smallpox, 2, 2.0f}, {ET::RabiesVirus, 5, 0.8f}}},
          {6.0f, {{ET::Smallpox, 2, 1.8f}, {ET::EbolaVirus, 1, 3.0f}, {ET::BubonicPlague, 1, 3.0f}}},
          {6.0f, {{ET::Smallpox, 3, 1.6f}, {ET::HIV, 4, 1.0f}, {ET::MRSA, 6, 0.6f}}} }
    };

    case 44: return {44, "Biofilm Fortress", 660, 13, 860.0f, 4, {{16,13}, {24,3}, {22,2}, {10,9}, {22,11}, {20,6}, {3,14}, {8,11}, {10,4}, {7,3}, {1,1}, {8,8}, {20,14}},
        // 3 paths
        {{{ {0,2}, {8,2}, {8,8}, {25,8} }},
         {{ {0,8}, {8,8}, {25,8} }},
         {{ {0,14}, {8,14}, {8,8}, {25,8} }}},
        { {3.0f, {{ET::BiofilmColony, 1, 3.0f}, {ET::MRSA, 5, 0.8f}}},
          {4.0f, {{ET::Norovirus, 8, 0.5f}, {ET::Plasmodium, 5, 0.8f}}},
          {4.0f, {{ET::BiofilmColony, 2, 2.5f}, {ET::Hookworm, 4, 1.0f}}},
          {5.0f, {{ET::HIV, 3, 1.2f}, {ET::CDifficile, 4, 1.0f}}},
          {5.0f, {{ET::BiofilmColony, 2, 2.0f}, {ET::AnthraxSpore, 3, 1.2f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 4, 1.0f}, {ET::Prion, 3, 1.2f}}},
          {6.0f, {{ET::BiofilmColony, 2, 1.8f}, {ET::RabiesVirus, 5, 0.8f}, {ET::Tuberculosis, 3, 1.2f}}},
          {6.0f, {{ET::BiofilmColony, 3, 1.6f}, {ET::EbolaVirus, 1, 3.0f}, {ET::HIV, 3, 1.0f}}},
          {6.0f, {{ET::BiofilmColony, 3, 1.4f}, {ET::Smallpox, 1, 3.0f}, {ET::BubonicPlague, 1, 3.0f}}} }
    };

    case 45: return {45, "Drug Resistant", 680, 13, 880.0f, 4, {{3,8}, {14,15}, {21,10}, {7,12}, {23,7}, {16,7}, {8,3}, {21,12}, {1,15}, {4,13}, {14,4}, {6,13}, {23,9}, {15,1}},
        {{{ {0,4}, {5,4}, {5,12}, {12,12}, {12,2}, {19,2}, {19,12}, {25,12} }},
         {{ {0,12}, {5,12}, {5,4}, {12,4}, {12,14}, {19,14}, {19,4}, {25,4} }}},
        { {3.0f, {{ET::Superbug, 1, 3.0f}}},
          {3.0f, {{ET::MRSA, 6, 0.6f}, {ET::CDifficile, 5, 0.8f}}},
          {4.0f, {{ET::Superbug, 1, 3.0f}, {ET::Tuberculosis, 3, 1.4f}}},
          {4.0f, {{ET::HIV, 3, 1.2f}, {ET::AnthraxSpore, 3, 1.2f}}},
          {5.0f, {{ET::Superbug, 1, 3.0f}, {ET::Plasmodium, 5, 0.8f}, {ET::NecrotizingFasciitis, 3, 1.2f}}},
          {5.0f, {{ET::BiofilmColony, 2, 2.0f}, {ET::Prion, 3, 1.2f}}},
          {5.0f, {{ET::Superbug, 2, 2.5f}, {ET::RabiesVirus, 5, 0.8f}}},
          {6.0f, {{ET::Superbug, 2, 2.0f}, {ET::EbolaVirus, 1, 3.0f}, {ET::MRSA, 6, 0.6f}}},
          {6.0f, {{ET::Superbug, 2, 1.8f}, {ET::BubonicPlague, 1, 3.0f}, {ET::HIV, 3, 1.0f}}},
          {6.0f, {{ET::Superbug, 3, 1.6f}, {ET::Smallpox, 1, 3.0f}, {ET::Tuberculosis, 3, 1.0f}}} }
    };

    case 46: return {46, "Containment Failure", 700, 12, 900.0f, 4, {{18,4}, {4,8}, {5,13}, {15,11}, {17,9}, {20,6}, {15,10}, {24,15}, {17,7}, {18,8}, {6,12}, {16,8}, {9,13}, {8,14}, {21,5}},
        // 3 paths, zigzag
        {{{ {0,2}, {6,2}, {6,6}, {13,6}, {13,2}, {25,2} }},
         {{ {0,8}, {6,8}, {13,8}, {20,8}, {25,8} }},
         {{ {0,14}, {6,14}, {6,10}, {13,10}, {13,14}, {25,14} }}},
        { {3.0f, {{ET::EbolaVirus, 1, 3.0f}, {ET::BubonicPlague, 1, 3.0f}}},
          {3.0f, {{ET::MRSA, 8, 0.5f}, {ET::Plasmodium, 5, 0.8f}}},
          {4.0f, {{ET::Superbug, 1, 3.0f}, {ET::HIV, 3, 1.2f}}},
          {4.0f, {{ET::NecrotizingFasciitis, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}}},
          {5.0f, {{ET::BiofilmColony, 2, 2.0f}, {ET::Smallpox, 1, 3.0f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 1.0f}, {ET::Prion, 4, 1.2f}}},
          {5.0f, {{ET::EbolaVirus, 2, 2.0f}, {ET::RabiesVirus, 5, 0.8f}}},
          {6.0f, {{ET::BubonicPlague, 2, 2.0f}, {ET::HIV, 4, 1.0f}, {ET::Tuberculosis, 3, 1.2f}}},
          {6.0f, {{ET::Superbug, 2, 2.0f}, {ET::EbolaVirus, 1, 2.5f}, {ET::Smallpox, 1, 2.5f}}},
          {6.0f, {{ET::BiofilmColony, 3, 1.6f}, {ET::NecrotizingFasciitis, 5, 0.8f}, {ET::MRSA, 8, 0.5f}}} }
    };

    case 47: return {47, "Quarantine Zone", 720, 11, 920.0f, 4, {{17,8}, {21,4}, {9,8}, {3,12}, {10,4}, {9,6}, {11,15}, {18,2}, {5,3}, {8,7}, {23,3}, {23,4}, {3,7}, {14,6}, {18,8}, {14,1}},
        {{{ {0,3}, {4,3}, {4,8}, {10,8}, {10,3}, {16,3}, {16,13}, {22,13}, {22,8}, {25,8} }},
         {{ {0,13}, {4,13}, {4,8}, {10,8}, {10,13}, {16,13}, {16,3}, {22,3}, {22,8}, {25,8} }}},
        { {3.0f, {{ET::Smallpox, 2, 2.0f}, {ET::MRSA, 6, 0.6f}}},
          {3.0f, {{ET::HIV, 3, 1.2f}, {ET::RabiesVirus, 5, 0.8f}}},
          {4.0f, {{ET::EbolaVirus, 2, 2.0f}, {ET::Plasmodium, 5, 0.8f}}},
          {4.0f, {{ET::BubonicPlague, 2, 2.0f}, {ET::Prion, 3, 1.2f}}},
          {5.0f, {{ET::Superbug, 2, 2.0f}, {ET::AnthraxSpore, 3, 1.0f}}},
          {5.0f, {{ET::BiofilmColony, 2, 1.8f}, {ET::NecrotizingFasciitis, 4, 1.0f}}},
          {5.0f, {{ET::CDifficile, 5, 0.8f}, {ET::Hookworm, 5, 0.8f}, {ET::Tuberculosis, 3, 1.2f}}},
          {6.0f, {{ET::EbolaVirus, 2, 1.8f}, {ET::Smallpox, 2, 1.8f}, {ET::HIV, 4, 0.8f}}},
          {6.0f, {{ET::Superbug, 2, 1.6f}, {ET::BubonicPlague, 2, 1.8f}, {ET::BiofilmColony, 2, 1.6f}}},
          {6.0f, {{ET::EbolaVirus, 2, 1.6f}, {ET::Prion, 4, 1.0f}, {ET::NecrotizingFasciitis, 5, 0.8f}, {ET::MRSA, 8, 0.5f}}} }
    };

    case 48: return {48, "Necropolis", 750, 11, 940.0f, 4, {{7,14}, {14,7}, {19,12}, {1,14}, {19,7}, {16,1}, {12,5}, {13,14}, {14,9}, {24,12}, {18,13}, {20,15}, {8,8}, {8,5}, {14,8}, {1,7}, {11,11}},
        // 3 paths
        {{{ {0,2}, {7,2}, {7,8}, {14,8}, {14,2}, {25,2} }},
         {{ {0,8}, {7,8}, {14,8}, {21,8}, {25,8} }},
         {{ {0,14}, {7,14}, {7,8}, {14,8}, {14,14}, {25,14} }}},
        { {3.0f, {{ET::NecrotizingFasciitis, 4, 1.2f}, {ET::MRSA, 6, 0.6f}}},
          {3.0f, {{ET::EbolaVirus, 2, 2.0f}, {ET::Plasmodium, 5, 0.8f}}},
          {4.0f, {{ET::BubonicPlague, 2, 2.0f}, {ET::CDifficile, 5, 0.8f}}},
          {4.0f, {{ET::Smallpox, 2, 2.0f}, {ET::HIV, 3, 1.0f}}},
          {5.0f, {{ET::Superbug, 2, 1.8f}, {ET::AnthraxSpore, 3, 1.0f}}},
          {5.0f, {{ET::BiofilmColony, 3, 1.6f}, {ET::Prion, 4, 1.0f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 5, 0.8f}, {ET::RabiesVirus, 5, 0.8f}, {ET::Tuberculosis, 3, 1.0f}}},
          {6.0f, {{ET::EbolaVirus, 2, 1.6f}, {ET::BubonicPlague, 2, 1.6f}, {ET::Smallpox, 2, 1.6f}}},
          {6.0f, {{ET::Superbug, 2, 1.4f}, {ET::BiofilmColony, 3, 1.4f}, {ET::HIV, 4, 0.8f}}},
          {6.0f, {{ET::EbolaVirus, 3, 1.4f}, {ET::NecrotizingFasciitis, 5, 0.6f}, {ET::Prion, 4, 0.8f}, {ET::MRSA, 8, 0.4f}}} }
    };

    case 49: return {49, "Breach Protocol", 780, 10, 960.0f, 4, {{22,13}, {13,12}, {6,14}, {15,15}, {5,10}, {18,1}, {13,10}, {19,11}, {1,2}, {21,7}, {5,14}, {15,3}, {2,5}, {13,6}, {7,8}, {11,6}, {13,5}, {14,5}},
        {{{ {0,2}, {4,2}, {4,8}, {10,8}, {10,2}, {16,2}, {16,14}, {22,14}, {22,8}, {25,8} }},
         {{ {0,14}, {4,14}, {4,8}, {10,8}, {10,14}, {16,14}, {16,2}, {22,2}, {22,8}, {25,8} }}},
        { {3.0f, {{ET::MRSA, 8, 0.4f}, {ET::Norovirus, 10, 0.4f}}},
          {3.0f, {{ET::EbolaVirus, 2, 1.8f}, {ET::RabiesVirus, 5, 0.8f}}},
          {4.0f, {{ET::BubonicPlague, 2, 1.8f}, {ET::HIV, 4, 1.0f}}},
          {4.0f, {{ET::Smallpox, 2, 1.8f}, {ET::Superbug, 2, 1.8f}}},
          {4.0f, {{ET::BiofilmColony, 3, 1.4f}, {ET::NecrotizingFasciitis, 4, 1.0f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}, {ET::Prion, 4, 1.0f}}},
          {5.0f, {{ET::EbolaVirus, 2, 1.6f}, {ET::BubonicPlague, 2, 1.6f}, {ET::Tuberculosis, 4, 1.0f}}},
          {5.0f, {{ET::Superbug, 2, 1.4f}, {ET::Smallpox, 2, 1.4f}, {ET::HIV, 4, 0.8f}}},
          {6.0f, {{ET::BiofilmColony, 3, 1.2f}, {ET::EbolaVirus, 2, 1.4f}, {ET::NecrotizingFasciitis, 5, 0.8f}}},
          {6.0f, {{ET::Superbug, 3, 1.2f}, {ET::BubonicPlague, 2, 1.4f}, {ET::Smallpox, 2, 1.4f}, {ET::Prion, 4, 0.8f}}},
          {6.0f, {{ET::EbolaVirus, 3, 1.2f}, {ET::HIV, 5, 0.8f}, {ET::MRSA, 10, 0.3f}}} }
    };

    case 50: return {50, "Containment Breach", 800, 10, 1000.0f, 4, {{3,8}, {1,12}, {18,1}, {12,4}, {21,2}, {21,1}, {1,4}, {7,14}, {1,10}, {5,4}, {5,8}, {22,2}, {19,4}, {15,12}, {9,13}, {12,3}, {20,10}, {24,12}},
        // 3 complex paths
        {{{ {0,2}, {5,2}, {5,6}, {12,6}, {12,2}, {19,2}, {19,8}, {25,8} }},
         {{ {0,8}, {5,8}, {12,8}, {19,8}, {25,8} }},
         {{ {0,14}, {5,14}, {5,10}, {12,10}, {12,14}, {19,14}, {19,8}, {25,8} }}},
        { {3.0f, {{ET::Norovirus, 12, 0.3f}, {ET::Rotavirus, 10, 0.4f}}},
          {3.0f, {{ET::EbolaVirus, 2, 1.6f}, {ET::BubonicPlague, 2, 1.6f}}},
          {3.0f, {{ET::Smallpox, 2, 1.6f}, {ET::Superbug, 2, 1.6f}}},
          {4.0f, {{ET::BiofilmColony, 3, 1.4f}, {ET::HIV, 4, 1.0f}, {ET::MRSA, 6, 0.5f}}},
          {4.0f, {{ET::NecrotizingFasciitis, 5, 0.8f}, {ET::Prion, 4, 1.0f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 1.0f}, {ET::CDifficile, 6, 0.8f}, {ET::RabiesVirus, 5, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 2, 1.4f}, {ET::BubonicPlague, 2, 1.4f}, {ET::Tuberculosis, 4, 1.0f}}},
          {5.0f, {{ET::Superbug, 2, 1.4f}, {ET::Smallpox, 2, 1.4f}, {ET::BiofilmColony, 2, 1.4f}}},
          {6.0f, {{ET::EbolaVirus, 3, 1.2f}, {ET::HIV, 5, 0.8f}, {ET::NecrotizingFasciitis, 5, 0.6f}}},
          {6.0f, {{ET::BubonicPlague, 3, 1.2f}, {ET::Superbug, 3, 1.2f}, {ET::Prion, 4, 0.8f}}},
          {6.0f, {{ET::Smallpox, 3, 1.0f}, {ET::BiofilmColony, 3, 1.0f}, {ET::EbolaVirus, 2, 1.2f}, {ET::MRSA, 10, 0.3f}}},
          {6.0f, {{ET::Superbug, 3, 1.0f}, {ET::BubonicPlague, 3, 1.0f}, {ET::EbolaVirus, 3, 1.0f}, {ET::HIV, 5, 0.6f}}} }
    };

    // ================================================================
    // CHAPTER 6: PANDEMIC PROTOCOL (L51-60)
    // Hardest paths, all enemy types, 700-1000 gold,
    // 8-15 lives, 1000-1200 battery
    // ================================================================

    case 51: return {51, "Patient Zero", 700, 15, 1000.0f, 5, {{4,13}, {6,5}, {4,10}, {1,15}, {10,10}, {22,15}, {13,7}, {23,4}, {3,10}, {23,14}, {21,4}, {4,12}},
        {{{ {0,3}, {4,3}, {4,8}, {10,8}, {10,3}, {16,3}, {16,13}, {22,13}, {22,8}, {25,8} }},
         {{ {0,13}, {4,13}, {4,8}, {10,8}, {10,13}, {16,13}, {16,3}, {22,3}, {22,8}, {25,8} }}},
        { {3.0f, {{ET::EbolaVirus, 2, 1.6f}, {ET::MRSA, 6, 0.5f}}},
          {3.0f, {{ET::BubonicPlague, 2, 1.6f}, {ET::HIV, 3, 1.0f}}},
          {4.0f, {{ET::Superbug, 2, 1.6f}, {ET::Tuberculosis, 3, 1.2f}}},
          {4.0f, {{ET::Smallpox, 2, 1.6f}, {ET::Prion, 4, 1.0f}}},
          {4.0f, {{ET::BiofilmColony, 3, 1.4f}, {ET::NecrotizingFasciitis, 4, 1.0f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}, {ET::RabiesVirus, 5, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 1.2f}, {ET::BubonicPlague, 2, 1.4f}, {ET::Plasmodium, 5, 0.8f}}},
          {5.0f, {{ET::Superbug, 2, 1.4f}, {ET::Smallpox, 2, 1.4f}, {ET::HIV, 4, 0.8f}}},
          {6.0f, {{ET::BiofilmColony, 3, 1.2f}, {ET::EbolaVirus, 2, 1.2f}, {ET::Hookworm, 6, 0.6f}}},
          {6.0f, {{ET::Superbug, 3, 1.0f}, {ET::BubonicPlague, 2, 1.2f}, {ET::NecrotizingFasciitis, 5, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::Smallpox, 3, 1.0f}, {ET::Prion, 4, 0.8f}, {ET::HIV, 5, 0.6f}}} }
    };

    case 52: return {52, "Plague Ward", 720, 14, 1020.0f, 5, {{10,14}, {22,10}, {4,13}, {19,13}, {2,6}, {18,7}, {22,6}, {3,9}, {21,6}, {1,14}, {14,14}, {16,2}, {14,6}},
        // 3 paths, weaving
        {{{ {0,2}, {6,2}, {6,6}, {12,6}, {12,2}, {18,2}, {18,8}, {25,8} }},
         {{ {0,8}, {6,8}, {12,8}, {18,8}, {25,8} }},
         {{ {0,14}, {6,14}, {6,10}, {12,10}, {12,14}, {18,14}, {18,8}, {25,8} }}},
        { {3.0f, {{ET::BubonicPlague, 2, 1.4f}, {ET::Norovirus, 10, 0.4f}}},
          {3.0f, {{ET::EbolaVirus, 2, 1.4f}, {ET::Plasmodium, 5, 0.8f}}},
          {4.0f, {{ET::Smallpox, 2, 1.4f}, {ET::HIV, 4, 1.0f}}},
          {4.0f, {{ET::Superbug, 2, 1.4f}, {ET::CDifficile, 5, 0.8f}}},
          {5.0f, {{ET::BubonicPlague, 2, 1.2f}, {ET::BiofilmColony, 3, 1.2f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 5, 0.8f}, {ET::AnthraxSpore, 4, 1.0f}}},
          {5.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::RabiesVirus, 5, 0.8f}, {ET::Tuberculosis, 3, 1.0f}}},
          {6.0f, {{ET::BubonicPlague, 3, 1.0f}, {ET::Superbug, 2, 1.2f}, {ET::Prion, 4, 0.8f}}},
          {6.0f, {{ET::Smallpox, 3, 1.0f}, {ET::BiofilmColony, 3, 1.0f}, {ET::HIV, 5, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}, {ET::Superbug, 3, 0.8f}, {ET::MRSA, 10, 0.3f}}} }
    };

    case 53: return {53, "Viral Storm", 740, 13, 1040.0f, 5, {{21,15}, {15,12}, {5,7}, {6,12}, {17,11}, {9,10}, {18,13}, {16,8}, {14,14}, {24,10}, {9,6}, {8,14}, {3,5}, {15,4}},
        {{{ {0,4}, {5,4}, {5,12}, {11,12}, {11,4}, {17,4}, {17,12}, {22,12}, {22,4}, {25,4} }},
         {{ {0,12}, {5,12}, {5,4}, {11,4}, {11,12}, {17,12}, {17,4}, {22,4}, {22,12}, {25,12} }}},
        { {3.0f, {{ET::Influenza, 15, 0.3f}, {ET::Rotavirus, 10, 0.4f}}},
          {3.0f, {{ET::EbolaVirus, 2, 1.4f}, {ET::RabiesVirus, 5, 0.8f}}},
          {4.0f, {{ET::Smallpox, 2, 1.4f}, {ET::BubonicPlague, 2, 1.4f}}},
          {4.0f, {{ET::Superbug, 2, 1.4f}, {ET::HIV, 4, 0.8f}}},
          {5.0f, {{ET::BiofilmColony, 3, 1.2f}, {ET::NecrotizingFasciitis, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::Prion, 4, 1.0f}, {ET::CDifficile, 5, 0.8f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 0.8f}, {ET::Tuberculosis, 4, 1.0f}, {ET::Plasmodium, 5, 0.8f}}},
          {6.0f, {{ET::BubonicPlague, 3, 1.0f}, {ET::Smallpox, 3, 1.0f}, {ET::HIV, 5, 0.6f}}},
          {6.0f, {{ET::Superbug, 3, 1.0f}, {ET::EbolaVirus, 3, 0.8f}, {ET::BiofilmColony, 3, 0.8f}}},
          {6.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}, {ET::NecrotizingFasciitis, 5, 0.6f}, {ET::Prion, 4, 0.6f}}} }
    };

    case 54: return {54, "Isolation Protocol", 760, 12, 1060.0f, 5, {{15,10}, {20,11}, {13,6}, {1,8}, {11,3}, {16,4}, {12,13}, {9,6}, {9,15}, {20,12}, {9,9}, {1,9}, {7,2}, {8,12}, {14,8}},
        // 3 paths, all converge
        {{{ {0,2}, {5,2}, {5,6}, {11,6}, {11,2}, {17,2}, {17,8}, {25,8} }},
         {{ {0,8}, {5,8}, {11,8}, {17,8}, {25,8} }},
         {{ {0,14}, {5,14}, {5,10}, {11,10}, {11,14}, {17,14}, {17,8}, {25,8} }}},
        { {3.0f, {{ET::Superbug, 2, 1.4f}, {ET::MRSA, 8, 0.4f}}},
          {3.0f, {{ET::EbolaVirus, 3, 1.2f}, {ET::HIV, 4, 0.8f}}},
          {4.0f, {{ET::BubonicPlague, 2, 1.2f}, {ET::Smallpox, 2, 1.2f}}},
          {4.0f, {{ET::BiofilmColony, 3, 1.2f}, {ET::NecrotizingFasciitis, 5, 0.8f}}},
          {5.0f, {{ET::AnthraxSpore, 4, 0.8f}, {ET::CDifficile, 6, 0.6f}, {ET::Prion, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::RabiesVirus, 6, 0.6f}, {ET::Tuberculosis, 4, 1.0f}}},
          {5.0f, {{ET::BubonicPlague, 3, 1.0f}, {ET::Superbug, 3, 1.0f}, {ET::Hookworm, 6, 0.6f}}},
          {6.0f, {{ET::Smallpox, 3, 0.8f}, {ET::BiofilmColony, 3, 0.8f}, {ET::HIV, 5, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::NecrotizingFasciitis, 5, 0.6f}, {ET::Prion, 5, 0.6f}}},
          {6.0f, {{ET::Superbug, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}, {ET::Smallpox, 3, 0.8f}, {ET::EbolaVirus, 2, 1.0f}}},
          {6.0f, {{ET::BiofilmColony, 3, 0.6f}, {ET::Superbug, 3, 0.6f}, {ET::HIV, 5, 0.5f}, {ET::MRSA, 10, 0.3f}}} }
    };

    case 55: return {55, "Mutagen Lab", 780, 12, 1080.0f, 5, {{18,13}, {8,12}, {16,11}, {23,8}, {15,13}, {1,2}, {10,4}, {13,12}, {8,5}, {22,10}, {12,8}, {18,9}, {12,7}, {24,9}, {11,6}},
        {{{ {0,3}, {5,3}, {5,8}, {10,8}, {10,3}, {15,3}, {15,13}, {20,13}, {20,8}, {25,8} }},
         {{ {0,13}, {5,13}, {5,8}, {10,8}, {10,13}, {15,13}, {15,3}, {20,3}, {20,8}, {25,8} }}},
        { {3.0f, {{ET::Influenza, 12, 0.3f}, {ET::Aspergillus, 6, 0.8f}}},
          {3.0f, {{ET::EbolaVirus, 3, 1.2f}, {ET::Plasmodium, 6, 0.6f}}},
          {4.0f, {{ET::Superbug, 2, 1.2f}, {ET::BubonicPlague, 2, 1.2f}}},
          {4.0f, {{ET::Smallpox, 3, 1.0f}, {ET::HIV, 4, 0.8f}}},
          {5.0f, {{ET::BiofilmColony, 3, 1.0f}, {ET::CDifficile, 6, 0.6f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 5, 0.6f}, {ET::AnthraxSpore, 4, 0.8f}, {ET::Prion, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::RabiesVirus, 6, 0.6f}, {ET::Tuberculosis, 4, 0.8f}}},
          {6.0f, {{ET::BubonicPlague, 3, 0.8f}, {ET::Superbug, 3, 0.8f}, {ET::Hookworm, 6, 0.6f}}},
          {6.0f, {{ET::Smallpox, 3, 0.8f}, {ET::BiofilmColony, 3, 0.8f}, {ET::HIV, 5, 0.5f}}},
          {6.0f, {{ET::EbolaVirus, 3, 0.6f}, {ET::NecrotizingFasciitis, 5, 0.5f}, {ET::Superbug, 3, 0.6f}, {ET::Prion, 4, 0.6f}}},
          {6.0f, {{ET::BubonicPlague, 3, 0.6f}, {ET::Smallpox, 3, 0.6f}, {ET::BiofilmColony, 3, 0.6f}, {ET::EbolaVirus, 3, 0.6f}}} }
    };

    case 56: return {56, "Total Lockdown", 800, 11, 1100.0f, 5, {{9,5}, {9,4}, {4,12}, {7,6}, {18,13}, {23,3}, {7,4}, {24,8}, {9,12}, {19,13}, {17,10}, {10,2}, {7,5}, {8,6}, {6,5}, {1,12}},
        // 3 twisting paths
        {{{ {0,2}, {4,2}, {4,6}, {10,6}, {10,2}, {16,2}, {16,8}, {25,8} }},
         {{ {0,8}, {4,8}, {10,8}, {16,8}, {25,8} }},
         {{ {0,14}, {4,14}, {4,10}, {10,10}, {10,14}, {16,14}, {16,8}, {25,8} }}},
        { {3.0f, {{ET::BubonicPlague, 3, 1.0f}, {ET::Norovirus, 12, 0.3f}}},
          {3.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::HIV, 4, 0.8f}}},
          {4.0f, {{ET::Superbug, 3, 1.0f}, {ET::Smallpox, 3, 1.0f}}},
          {4.0f, {{ET::BiofilmColony, 3, 0.8f}, {ET::NecrotizingFasciitis, 5, 0.6f}}},
          {5.0f, {{ET::AnthraxSpore, 5, 0.8f}, {ET::CDifficile, 6, 0.6f}, {ET::Prion, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}, {ET::Tuberculosis, 4, 0.8f}}},
          {5.0f, {{ET::Superbug, 3, 0.8f}, {ET::Smallpox, 3, 0.8f}, {ET::RabiesVirus, 6, 0.6f}}},
          {6.0f, {{ET::BiofilmColony, 4, 0.6f}, {ET::HIV, 5, 0.6f}, {ET::Plasmodium, 6, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 3, 0.6f}, {ET::NecrotizingFasciitis, 6, 0.5f}, {ET::Prion, 5, 0.6f}}},
          {6.0f, {{ET::Superbug, 3, 0.6f}, {ET::BubonicPlague, 3, 0.6f}, {ET::Smallpox, 3, 0.6f}, {ET::EbolaVirus, 3, 0.6f}}},
          {6.0f, {{ET::BiofilmColony, 4, 0.5f}, {ET::Superbug, 4, 0.5f}, {ET::HIV, 5, 0.5f}, {ET::MRSA, 12, 0.3f}}} }
    };

    case 57: return {57, "Extinction Event", 850, 10, 1120.0f, 5, {{18,3}, {9,1}, {2,9}, {10,12}, {5,11}, {16,2}, {1,10}, {10,8}, {16,8}, {11,3}, {2,5}, {3,7}, {19,11}, {22,1}, {5,3}, {19,5}},
        {{{ {0,2}, {5,2}, {5,8}, {12,8}, {12,2}, {19,2}, {19,14}, {25,14} }},
         {{ {0,14}, {5,14}, {5,8}, {12,8}, {12,14}, {19,14}, {19,2}, {25,2} }}},
        { {3.0f, {{ET::DustMite, 25, 0.2f}, {ET::Rhinovirus, 15, 0.3f}}},
          {3.0f, {{ET::EbolaVirus, 3, 1.0f}, {ET::BubonicPlague, 3, 1.0f}}},
          {4.0f, {{ET::Smallpox, 3, 1.0f}, {ET::Superbug, 3, 1.0f}}},
          {4.0f, {{ET::BiofilmColony, 3, 0.8f}, {ET::HIV, 5, 0.6f}}},
          {5.0f, {{ET::NecrotizingFasciitis, 5, 0.6f}, {ET::Prion, 5, 0.6f}, {ET::AnthraxSpore, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::CDifficile, 6, 0.5f}, {ET::Tuberculosis, 4, 0.8f}}},
          {5.0f, {{ET::BubonicPlague, 3, 0.8f}, {ET::RabiesVirus, 6, 0.5f}, {ET::Hookworm, 6, 0.5f}}},
          {6.0f, {{ET::Superbug, 3, 0.6f}, {ET::Smallpox, 3, 0.6f}, {ET::BiofilmColony, 4, 0.6f}}},
          {6.0f, {{ET::EbolaVirus, 4, 0.6f}, {ET::NecrotizingFasciitis, 6, 0.5f}, {ET::HIV, 5, 0.5f}}},
          {6.0f, {{ET::BubonicPlague, 4, 0.6f}, {ET::Superbug, 4, 0.6f}, {ET::Prion, 5, 0.5f}, {ET::Plasmodium, 6, 0.5f}}},
          {6.0f, {{ET::EbolaVirus, 4, 0.5f}, {ET::Smallpox, 4, 0.5f}, {ET::BiofilmColony, 4, 0.5f}, {ET::Superbug, 3, 0.5f}}},
          {6.0f, {{ET::EbolaVirus, 4, 0.5f}, {ET::BubonicPlague, 4, 0.5f}, {ET::Superbug, 4, 0.5f}, {ET::HIV, 6, 0.4f}, {ET::MRSA, 10, 0.3f}}} }
    };

    case 58: return {58, "Ground Zero", 900, 9, 1140.0f, 5, {{3,4}, {4,9}, {14,10}, {20,13}, {20,4}, {17,7}, {15,15}, {15,5}, {19,7}, {10,10}, {20,1}, {20,12}, {4,13}, {7,11}, {7,5}, {22,2}, {6,4}, {6,9}, {3,3}},
        // 3 complex paths
        {{{ {0,2}, {4,2}, {4,6}, {9,6}, {9,2}, {14,2}, {14,10}, {20,10}, {20,2}, {25,2} }},
         {{ {0,8}, {4,8}, {9,8}, {14,8}, {14,10}, {20,10}, {25,10} }},
         {{ {0,14}, {4,14}, {4,10}, {9,10}, {9,14}, {14,14}, {14,10}, {20,10}, {20,14}, {25,14} }}},
        { {3.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::Norovirus, 15, 0.3f}}},
          {3.0f, {{ET::BubonicPlague, 3, 0.8f}, {ET::MRSA, 8, 0.4f}}},
          {3.0f, {{ET::Superbug, 3, 0.8f}, {ET::Smallpox, 3, 0.8f}}},
          {4.0f, {{ET::BiofilmColony, 4, 0.6f}, {ET::HIV, 5, 0.6f}}},
          {4.0f, {{ET::NecrotizingFasciitis, 6, 0.5f}, {ET::Prion, 5, 0.6f}}},
          {5.0f, {{ET::AnthraxSpore, 5, 0.6f}, {ET::CDifficile, 6, 0.5f}, {ET::Tuberculosis, 4, 0.8f}}},
          {5.0f, {{ET::EbolaVirus, 4, 0.6f}, {ET::BubonicPlague, 3, 0.6f}, {ET::RabiesVirus, 6, 0.5f}}},
          {5.0f, {{ET::Superbug, 4, 0.6f}, {ET::Smallpox, 4, 0.6f}, {ET::Plasmodium, 6, 0.5f}}},
          {6.0f, {{ET::BiofilmColony, 4, 0.5f}, {ET::NecrotizingFasciitis, 6, 0.4f}, {ET::HIV, 6, 0.5f}}},
          {6.0f, {{ET::EbolaVirus, 4, 0.5f}, {ET::BubonicPlague, 4, 0.5f}, {ET::Prion, 5, 0.5f}}},
          {6.0f, {{ET::Superbug, 4, 0.5f}, {ET::Smallpox, 4, 0.5f}, {ET::BiofilmColony, 4, 0.5f}, {ET::EbolaVirus, 3, 0.5f}}},
          {6.0f, {{ET::Superbug, 4, 0.4f}, {ET::BubonicPlague, 4, 0.4f}, {ET::EbolaVirus, 4, 0.4f}, {ET::HIV, 6, 0.4f}, {ET::Tuberculosis, 4, 0.6f}}} }
    };

    case 59: return {59, "Omega Strain", 950, 8, 1160.0f, 5, {{1,7}, {15,12}, {20,8}, {10,1}, {8,5}, {23,5}, {23,14}, {15,2}, {22,4}, {9,13}, {21,10}, {22,13}, {7,7}, {4,9}, {8,11}, {5,15}, {9,14}, {5,2}, {2,3}, {10,10}},
        {{{ {0,3}, {5,3}, {5,8}, {11,8}, {11,3}, {17,3}, {17,13}, {22,13}, {22,8}, {25,8} }},
         {{ {0,13}, {5,13}, {5,8}, {11,8}, {11,13}, {17,13}, {17,3}, {22,3}, {22,8}, {25,8} }}},
        { {3.0f, {{ET::PandemicOmega, 1, 3.0f}}},
          {3.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}}},
          {4.0f, {{ET::Superbug, 3, 0.8f}, {ET::Smallpox, 3, 0.8f}}},
          {4.0f, {{ET::BiofilmColony, 4, 0.6f}, {ET::HIV, 5, 0.6f}}},
          {4.0f, {{ET::NecrotizingFasciitis, 5, 0.5f}, {ET::Prion, 5, 0.6f}, {ET::AnthraxSpore, 4, 0.6f}}},
          {5.0f, {{ET::PandemicOmega, 1, 3.0f}, {ET::EbolaVirus, 3, 0.6f}}},
          {5.0f, {{ET::CDifficile, 6, 0.5f}, {ET::RabiesVirus, 6, 0.5f}, {ET::Tuberculosis, 4, 0.8f}}},
          {5.0f, {{ET::BubonicPlague, 4, 0.6f}, {ET::Superbug, 4, 0.6f}, {ET::Plasmodium, 6, 0.5f}}},
          {6.0f, {{ET::Smallpox, 4, 0.6f}, {ET::BiofilmColony, 4, 0.5f}, {ET::HIV, 6, 0.4f}}},
          {6.0f, {{ET::EbolaVirus, 4, 0.5f}, {ET::NecrotizingFasciitis, 6, 0.4f}, {ET::Prion, 5, 0.5f}}},
          {6.0f, {{ET::PandemicOmega, 1, 3.0f}, {ET::Superbug, 4, 0.5f}, {ET::BubonicPlague, 4, 0.5f}}},
          {6.0f, {{ET::PandemicOmega, 2, 2.5f}, {ET::EbolaVirus, 3, 0.5f}, {ET::MRSA, 10, 0.3f}, {ET::HIV, 6, 0.4f}}} }
    };

    case 60: return {60, "Pandemic Protocol", 1000, 8, 1200.0f, 5, {{24,14}, {19,15}, {10,8}, {4,8}, {23,5}, {23,7}, {9,9}, {18,8}, {15,2}, {20,1}, {14,12}, {11,10}, {9,1}, {3,4}, {22,14}, {19,10}, {1,13}, {9,10}, {2,13}},
        // Final level: 3 paths, maximum complexity
        {{{ {0,2}, {4,2}, {4,6}, {9,6}, {9,2}, {14,2}, {14,8}, {25,8} }},
         {{ {0,8}, {4,8}, {9,8}, {14,8}, {25,8} }},
         {{ {0,14}, {4,14}, {4,10}, {9,10}, {9,14}, {14,14}, {14,8}, {25,8} }}},
        { {3.0f, {{ET::Rhinovirus, 20, 0.2f}, {ET::DustMite, 20, 0.2f}, {ET::EColi, 15, 0.3f}}},
          {3.0f, {{ET::EbolaVirus, 3, 0.8f}, {ET::BubonicPlague, 3, 0.8f}, {ET::MRSA, 8, 0.3f}}},
          {3.0f, {{ET::Superbug, 3, 0.8f}, {ET::Smallpox, 3, 0.8f}, {ET::BiofilmColony, 3, 0.8f}}},
          {4.0f, {{ET::HIV, 5, 0.6f}, {ET::NecrotizingFasciitis, 6, 0.5f}, {ET::Prion, 5, 0.6f}}},
          {4.0f, {{ET::AnthraxSpore, 5, 0.6f}, {ET::CDifficile, 6, 0.5f}, {ET::RabiesVirus, 6, 0.5f}}},
          {4.0f, {{ET::PandemicOmega, 1, 3.0f}, {ET::EbolaVirus, 3, 0.6f}, {ET::Tuberculosis, 4, 0.6f}}},
          {5.0f, {{ET::BubonicPlague, 4, 0.5f}, {ET::Superbug, 4, 0.5f}, {ET::Plasmodium, 6, 0.4f}}},
          {5.0f, {{ET::Smallpox, 4, 0.5f}, {ET::BiofilmColony, 4, 0.5f}, {ET::Hookworm, 6, 0.4f}}},
          {5.0f, {{ET::PandemicOmega, 1, 3.0f}, {ET::EbolaVirus, 4, 0.5f}, {ET::HIV, 6, 0.4f}}},
          {6.0f, {{ET::NecrotizingFasciitis, 6, 0.4f}, {ET::Prion, 6, 0.4f}, {ET::AnthraxSpore, 5, 0.5f}}},
          {6.0f, {{ET::Superbug, 4, 0.4f}, {ET::BubonicPlague, 4, 0.4f}, {ET::Smallpox, 4, 0.4f}, {ET::BiofilmColony, 4, 0.4f}}},
          {6.0f, {{ET::PandemicOmega, 2, 2.0f}, {ET::EbolaVirus, 4, 0.4f}, {ET::Superbug, 4, 0.4f}, {ET::HIV, 6, 0.3f}, {ET::MRSA, 12, 0.2f}}} }
    };

    default:
        // Fallback: return level 1 data for invalid level numbers
        return get_level(1);
    }
}
