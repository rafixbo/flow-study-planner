import '../models/student_profile.dart';

class SubjectDef {
  final String id;
  final String name;
  final String level; // SSC | HSC
  final String stream; // Common | Science | Commerce | Arts (SSC: Common)
  final String color; // hex without '#'
  final String abbr;
  const SubjectDef(this.id, this.name, this.level, this.stream, this.color, this.abbr);
}

class ChapterDef {
  final String id; // "<subjectId>_c<n>"
  final String subjectId;
  final int number;
  final String name;
  final String summary;
  const ChapterDef(this.id, this.subjectId, this.number, this.name, this.summary);
}

class FormulaDef {
  final String id; // "<chapterId>_f<n>"
  final String chapterId;
  final String name;
  final String expression;
  final String note;
  const FormulaDef(this.id, this.chapterId, this.name, this.expression, this.note);
}

class Curriculum {
  static final List<SubjectDef> allSubjects = _subjects();
  static final List<ChapterDef> allChapters = _chapters();
  static final List<FormulaDef> allFormulas = _formulas();

  static List<SubjectDef> subjectsForProfile(StudentProfile? p) {
    if (p == null) return const [];
    if (p.educationLevel == 'SSC') {
      return allSubjects.where((s) => s.level == 'SSC').toList();
    }
    final stream = p.stream ?? 'Science';
    return allSubjects
        .where((s) =>
            s.level == 'HSC' && (s.stream == 'Common' || s.stream == stream))
        .toList();
  }

  static SubjectDef? subjectById(String? id) {
    if (id == null) return null;
    for (final s in allSubjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  static ChapterDef? chapterById(String? id) {
    if (id == null) return null;
    for (final c in allChapters) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<ChapterDef> chaptersForSubject(String subjectId) {
    final list = allChapters.where((c) => c.subjectId == subjectId).toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    return list;
  }

  static List<FormulaDef> formulasForChapter(String chapterId) =>
      allFormulas.where((f) => f.chapterId == chapterId).toList();

  static String chapterIdFor(String subjectId, int n) => '${subjectId}_c$n';

  // ---------------------------------------------------------------- subjects
  static List<SubjectDef> _subjects() => const [
        // SSC
        SubjectDef('ssc_bangla1', 'Bangla 1st Paper', 'SSC', 'Common', 'F87171', 'বা১'),
        SubjectDef('ssc_bangla2', 'Bangla 2nd Paper', 'SSC', 'Common', 'FB7185', 'বা২'),
        SubjectDef('ssc_english1', 'English 1st Paper', 'SSC', 'Common', '60A5FA', 'E1'),
        SubjectDef('ssc_english2', 'English 2nd Paper', 'SSC', 'Common', '38BDF8', 'E2'),
        SubjectDef('ssc_math', 'General Mathematics', 'SSC', 'Common', '34D399', 'Ma'),
        SubjectDef('ssc_science', 'General Science', 'SSC', 'Common', 'FBBF24', 'Sc'),
        SubjectDef('ssc_bgs', 'Bangladesh & Global Studies', 'SSC', 'Common', 'A78BFA', 'BG'),
        SubjectDef('ssc_religion', 'Religion & Moral Education', 'SSC', 'Common', '2DD4BF', 'Re'),
        SubjectDef('ssc_ict', 'Information & Communication Technology', 'SSC', 'Common', '94A3B8', 'ICT'),
        SubjectDef('ssc_peh', 'Physical Education & Health', 'SSC', 'Common', 'FB923C', 'PE'),
        // HSC common
        SubjectDef('hsc_bangla', 'Bangla', 'HSC', 'Common', 'F87171', 'বা'),
        SubjectDef('hsc_english', 'English', 'HSC', 'Common', '60A5FA', 'En'),
        SubjectDef('hsc_ict', 'Information & Communication Technology', 'HSC', 'Common', '94A3B8', 'ICT'),
        // HSC Science
        SubjectDef('hsc_physics', 'Physics', 'HSC', 'Science', 'C084FC', 'Ph'),
        SubjectDef('hsc_chemistry', 'Chemistry', 'HSC', 'Science', 'FB923C', 'Ch'),
        SubjectDef('hsc_biology', 'Biology', 'HSC', 'Science', '2DD4BF', 'Bi'),
        SubjectDef('hsc_hmath', 'Higher Mathematics', 'HSC', 'Science', '34D399', 'HM'),
        // HSC Commerce
        SubjectDef('hsc_accounting', 'Accounting', 'HSC', 'Commerce', 'C084FC', 'Ac'),
        SubjectDef('hsc_finance', 'Finance & Banking', 'HSC', 'Commerce', 'FBBF24', 'Fi'),
        SubjectDef('hsc_business', 'Business Management', 'HSC', 'Commerce', '38BDF8', 'Bu'),
        SubjectDef('hsc_economics_c', 'Economics', 'HSC', 'Commerce', '34D399', 'Ec'),
        // HSC Arts
        SubjectDef('hsc_history', 'History', 'HSC', 'Arts', 'F87171', 'Hi'),
        SubjectDef('hsc_geography', 'Geography', 'HSC', 'Arts', 'FB923C', 'Ge'),
        SubjectDef('hsc_civics', 'Civics & Good Governance', 'HSC', 'Arts', '60A5FA', 'Ci'),
        SubjectDef('hsc_economics_a', 'Economics', 'HSC', 'Arts', '34D399', 'Ec'),
        SubjectDef('hsc_socialwork', 'Social Work', 'HSC', 'Arts', 'A78BFA', 'SW'),
      ];

  // ---------------------------------------------------------------- chapters
  static List<ChapterDef> _chapters() {
    final raw = _chapterRaw();
    final out = <ChapterDef>[];
    raw.forEach((subjectId, list) {
      for (var i = 0; i < list.length; i++) {
        out.add(ChapterDef(
          chapterIdFor(subjectId, i + 1),
          subjectId,
          i + 1,
          list[i][0],
          list[i][1],
        ));
      }
    });
    return out;
  }

  static Map<String, List<List<String>>> _chapterRaw() => {
        'ssc_bangla1': [
          ['গদ্যাংশ (Prose)', 'অপরিচিতা, বিলাসী, আমার পথসহ গুরুত্বপূর্ণ গদ্যের সারসংক্ষেপ ও শব্দার্থ।'],
          ['পদ্যাংশ (Poetry)', 'সোনার তরী, বিদ্রোহী, তাহারেই পড়ে মনে — কবিতার মূলভাব ও চরণ বিশ্লেষণ।'],
          ['উপন্যাস: লালসালু', 'লালসালু উপন্যাসের কাহিনি, চরিত্র (মজিদ, রহিমা) ও প্রতীক।'],
          ['নাটক: সিরাজউদ্দৌলা', 'সিরাজউদ্দৌলা নাটকের সংলাপ, চরিত্র ও ঐতিহাসিক প্রেক্ষাপট।'],
          ['সৃজনশীল ও বহুনির্বাচনি', 'উদ্দীপকভিত্তিক প্রশ্ন উত্তর কৌশল ও গুরুত্বপূর্ণ MCQ।'],
        ],
        'ssc_bangla2': [
          ['বাংলা ব্যাকরণ ও নির্মিতি', 'ধ্বনি, শব্দ, পদ, বাক্য গঠনের মূল নিয়ম।'],
          ['কারক ও বিভক্তি', '৬ প্রকার কারক, বিভক্তি চিহ্ন ও উদাহরণ।'],
          ['সমাস', 'তৎপুরুষ, দ্বন্দ্ব, বহুব্রীহি, কর্মধারয়, দ্বিগু, অব্যয়ীভাব সমাস।'],
          ['বাচ্য ও বাক্য রূপান্তর', 'কর্তৃবাচ্য, কর্মবাচ্য, ভাববাচ্য এবং সরল/জটিল/যৌগিক বাক্য।'],
          ['পরিভাষা, সন্ধি ও বিপরীত শব্দ', 'প্রযুক্তিগত পরিভাষা, সন্ধি বিচ্ছেদ, বিপরীতার্থক শব্দ।'],
          ['রচনা ও পত্র লিখন', 'প্রবন্ধ রচনা, চিঠি/দরখাস্ত, সংবাদ প্রতিবেদন লেখার কৌশল।'],
        ],
        'ssc_english1': [
          ['Seen Passage & MCQ', 'Passage comprehension, vocabulary in context, true/false.'],
          ['Poems', 'Theme, rhyme, figurative language of the prescribed poems.'],
          ['Grammar in Context', 'Right form of verbs, narration, modifiers in passage clues.'],
          ['Writing: Paragraph & Composition', 'Paragraph writing, composition structure and connectors.'],
          ['Dialogue & Informal Letter', 'Dialogue writing and informal letter format.'],
        ],
        'ssc_english2': [
          ['Right Form of Verbs', 'Tense selection in blanks using clues in the sentence.'],
          ['Narration (Direct & Indirect)', 'Reported speech rules for statements, questions, exclamations.'],
          ['Modifiers & Connectors', 'Adjective/adverb placement and linking words.'],
          ['Transformation of Sentences', 'Affirmative/negative, assertive/interrogative, degree change.'],
          ['Punctuation & Capitalization', 'Full stops, commas, quotation marks and capital letters.'],
          ['Synonyms, Antonyms & Suffix/Prefix', 'Word formation with suffixes, prefixes and opposite words.'],
        ],
        'ssc_math': [
          ['Real Numbers', 'Rational/irrational numbers, square roots, HCF-LCM in real set.'],
          ['Sets and Functions', 'Venn diagrams, set operations, domain-range, f(x).'],
          ['Algebraic Expressions', 'Identities, factorisation, (a±b)² expansions.'],
          ['Exponents and Logarithms', 'Laws of indices and logarithms, solving exponential equations.'],
          ['Linear Equations & Inequations', 'Simultaneous equations, simple inequalities on number line.'],
          ['Geometry: Lines, Angles & Triangles', 'Parallel lines, triangle congruency, properties of angles.'],
          ['Practical Geometry', 'Construction of triangles, quadrilaterals and circles.'],
          ['Trigonometry', 'sin, cos, tan ratios and standard angles, height-distance.'],
          ['Statistics', 'Mean, median, mode, frequency table and ogive.'],
          ['Mensuration & Probability', 'Area/perimeter of plane figures, simple probability.'],
        ],
        'ssc_science': [
          ['Scientific Attitude & Measurement', 'SI units, measuring instruments, significant figures.'],
          ['Motion: Speed & Velocity', 'Distance-displacement, speed, velocity, acceleration graphs.'],
          ['Force & Newton\'s Laws', 'Inertia, F = ma, action-reaction, friction.'],
          ['Work, Energy & Power', 'Work-energy theorem, potential & kinetic energy, power.'],
          ['Matter & Atomic Structure', 'Atoms, molecules, protons/neutrons/electrons, isotopes.'],
          ['Chemical Reactions & Equations', 'Balancing equations, types of reactions, symbol writing.'],
          ['Acids, Bases & Salts', 'pH scale, indicators, neutralisation, common salts.'],
          ['Light & Reflection', 'Mirror formula, refraction, lenses, eye defects.'],
          ['Electricity', "Ohm's law, series-parallel circuits, electric power and safety."],
          ['Cell, Tissue & Living Organisms', 'Cell organelles, plant/animal tissues, classification basics.'],
          ['Reproduction & Heredity', 'Photosynthesis, human reproduction, Mendel\'s laws basics.'],
          ['Ecosystem & Environment', 'Food chain, biodiversity, pollution and climate.'],
        ],
        'ssc_bgs': [
          ['Bangladesh: Physical Features', 'Rivers, deltas, climate, geology and natural resources.'],
          ['Bangladesh: People & Society', 'Population, ethnicity, language movement, culture.'],
          ['Liberation War & History', '1952, 1971 liberation war timeline and key events.'],
          ['Global Geography', 'Continents, oceans, latitude-longitude, time zones.'],
          ['States & Governments of the World', 'Democracy, governance, international organisations (UN, OIC).'],
          ['Economy & Development', 'Agriculture, industry, GDP, sustainable development goals.'],
        ],
        'ssc_religion': [
          ['Belief & Worship', 'Core beliefs, articles of faith, acts of worship.'],
          ['Moral Teachings', 'Truthfulness, patience, kindness, honesty in daily life.'],
          ['Holy Texts & Prophets', 'Stories and lessons from holy books and prophets.'],
          ['Social & Family Values', 'Rights of parents, neighbours, service to humanity.'],
        ],
        'ssc_ict': [
          ['Information Technology & World', 'Computer basics, generations, types of computers.'],
          ['Communication Systems & Networking', 'LAN/WAN, topology, bandwidth, cloud basics.'],
          ['Number Systems & Digital Devices', 'Binary/octal/hexadecimal conversion, logic gates.'],
          ['Web Design & HTML', 'HTML tags, lists, tables, images and hyperlinks.'],
          ['Programming Language (C Basics)', 'Variables, loops, conditions in C programs.'],
          ['Database Management', 'Table, field, record, primary key, SQL basics.'],
        ],
        'ssc_peh': [
          ['Health, Hygiene & Nutrition', 'Balanced diet, personal hygiene, diseases prevention.'],
          ['Physical Exercise & Fitness', 'Warm-up, exercise types, fitness components.'],
          ['Games & Sports Skills', 'Rules and basic skills of major games taught.'],
          ['First Aid & Safety', 'Bandaging, CPR basics, handling common injuries.'],
        ],
        'hsc_bangla': [
          ['গদ্যাংশ', 'অপরিচিতা, বিলাসী, আমার পথ, মানবকল্যাণসহ গদ্যের বিশ্লেষণ।'],
          ['পদ্যাংশ', 'সোনার তরী, বিদ্রোহী, প্রতিদান, তাহারেই পড়ে মনে ও অন্যান্য কবিতা।'],
          ['উপন্যাস: লালসালু', 'মজিদের চরিত্র, গ্রামীণ সমাজ ও প্রতীকী বিশ্লেষণ।'],
          ['নাটক: সিরাজউদ্দৌলা', 'ঐতিহাসিক নাটকের চরিত্র, সংলাপ ও রচনাশৈলী।'],
          ['সৃজনশীল উত্তর কৌশল', 'উদ্দীপক বিশ্লেষণ, জ্ঞান-অনুধাবন-প্রয়োগ-উচ্চতর দক্ষতা ধাপ।'],
        ],
        'hsc_english': [
          ['Seen Passage & Vocabulary', 'Comprehension, inference and vocabulary in context.'],
          ['Poetry & Prose Themes', 'Themes, literary devices and critical appreciation.'],
          ['Grammar for HSC', 'Embedded clauses, modifiers, narration, voice.'],
          ['Writing Skills', 'Essay, paragraph, email/letter, report writing formats.'],
          ['Summary & Rewriting', 'Summarising passages and rewriting without changing meaning.'],
        ],
        'hsc_ict': [
          ['World & Bangladesh Context', 'ICT in education, health, governance; emerging technologies.'],
          ['Communication & Networking', 'Network topology, protocols, server-client, wireless media.'],
          ['Number Systems & Boolean Logic', 'Binary arithmetic, Boolean algebra, logic gates, circuits.'],
          ['Web Design & HTML', 'HTML structure, tables, forms, CSS basics, website publishing.'],
          ['Programming in C', 'Loops, arrays, functions, recursion, file handling basics.'],
          ['Database Management System', 'ER diagram, SQL queries, normalisation basics.'],
        ],
        'hsc_physics': [
          ['Vectors', 'Addition/subtraction, dot & cross product, components, resolution.'],
          ['Dynamics (Newtonian Mechanics)', "Newton's laws, friction, circular motion, projectile."],
          ['Work, Energy & Power', 'Work-energy theorem, conservation of energy, power.'],
          ['Gravitation', "Newton's law of gravitation, g variation, Kepler's laws."],
          ['Periodic Motion', 'SHM, pendulum, simple harmonic equations, energy in SHM.'],
          ['Fluid Mechanics', 'Pressure, Pascal, Archimedes, Bernoulli, viscosity, surface tension.'],
          ['Thermodynamics', 'Zeroth/first/second law, Carnot engine, entropy basics.'],
          ['Electrostatics', "Coulomb's law, electric field & potential, capacitance."],
          ['Current Electricity', 'Ohm law, Kirchhoff, meter bridge, heating effect.'],
          ['Magnetism & Electromagnetism', 'Lorentz force, Hall effect, moving coil galvanometer.'],
          ['Electromagnetic Induction & AC', 'Faraday law, inductance, LCR resonance, AC power.'],
          ['Geometrical Optics', 'Reflection/refraction, lenses, optical instruments.'],
          ['Physical Optics', 'Interference, diffraction, polarisation, Young double slit.'],
          ['Modern Physics & Electronics', 'Photon, photoelectric effect, Bohr model, semiconductors, logic gates.'],
        ],
        'hsc_chemistry': [
          ['Laboratory Safety & Measurement', 'Significant figures, volumetric glassware, uncertainty.'],
          ['Atomic Model & Bohr Theory', 'Spectra, quantum numbers, orbital shapes.'],
          ['Periodic Properties of Elements', 'Ionisation energy, electron affinity, electronegativity trends.'],
          ['Chemical Bonding', 'Ionic/covalent/metallic bonds, VSEPR, molecular geometry.'],
          ['States of Matter & Intermolecular Forces', 'Gas laws, liquid structure, hydrogen bonding, viscosity.'],
          ['Thermodynamics of Chemical Change', 'Enthalpy, entropy, Gibbs energy, Hess law.'],
          ['Chemical Equilibrium', 'Kc, Kp, Le Chatelier principle, buffer solutions.'],
          ['Electrochemistry', 'Galvanic cell, EMF, Nernst equation, electrolysis.'],
          ['Chemical Kinetics', 'Rate law, order, half-life, Arrhenius equation.'],
          ['Organic Chemistry: Introduction & Hydrocarbons', 'IUPAC naming, isomerism, alkanes/alkenes/alkynes reactions.'],
          ['Organic: Haloalkanes, Alcohols & Ethers', 'SN1/SN2, dehydration, Williamson synthesis.'],
          ['Organic: Carbonyl Compounds & Acids', 'Aldehydes, ketones, carboxylic acids, derivatives.'],
          ['Nitrogen Compounds & Biomolecules', 'Amines, amides, amino acids, carbohydrates, proteins, polymers.'],
        ],
        'hsc_biology': [
          ['Cell & Its Structure', 'Organelles, membrane, cytoskeleton, cell division.'],
          ['Cell Division & Genetics Basics', 'Mitosis/meiosis, chromosomes, DNA structure.'],
          ['Biomolecules', 'Proteins, enzymes, nucleic acids, vitamins.'],
          ['Microbiology: Viruses & Bacteria', 'Structure, life cycles, diseases and prevention.'],
          ['Plant Physiology', 'Photosynthesis, respiration, transpiration, minerals.'],
          ['Human Physiology: Digestion & Absorption', 'Digestive system, enzymes, absorption, nutrition.'],
          ['Human Physiology: Circulation', 'Heart, blood vessels, cardiac cycle, ECG basics.'],
          ['Human Physiology: Nervous & Coordination', 'Neuron, brain, reflex arc, hormones.'],
          ['Genetics & Evolution', 'Mendel laws, linkage, mutation, natural selection.'],
          ['Biotechnology', 'Recombinant DNA, PCR, genetically modified organisms.'],
        ],
        'hsc_hmath': [
          ['Matrices & Determinants', 'Matrix operations, inverse, Cramer\'s rule, determinants.'],
          ['Vectors', 'Vector algebra in 2D/3D, dot/cross, equations of lines/planes.'],
          ['Straight Lines', 'Slope, intercepts, distance, families of lines.'],
          ['Circles', 'Standard equation, tangent, chord, polar concepts.'],
          ['Permutations & Combinations', 'Counting principles, factorials, arrangements with repetition.'],
          ['Binomial Theorem & Series', 'Expansion, general term, coefficients, series sums.'],
          ['Conic Sections', 'Parabola, ellipse, hyperbola standard forms and tangents.'],
          ['Inverse Trigonometric Functions', 'Principal values, identities, equations.'],
          ['Functions, Graphs & Limits', 'Domain/range, continuity, limit evaluation.'],
          ['Differentiation', 'Rules, chain/product/quotient, maxima-minima, tangency.'],
          ['Integration', 'Indefinite/definite integrals, area under curves, substitution.'],
          ['Complex Numbers', 'Argand diagram, modulus-argument, De Moivre theorem.'],
        ],
        'hsc_accounting': [
          ['Introduction to Accounting', 'GAAP concepts, accounting equation, double entry.'],
          ['Journal & Ledger', 'Journalising transactions, posting to ledger accounts.'],
          ['Trial Balance & Adjustments', 'Prepaid/outstanding, depreciation, accrual adjustments.'],
          ['Financial Statements', 'Income statement and balance sheet preparation.'],
          ['Bank Reconciliation', 'Cash book vs bank statement differences.'],
          ['Ratio Analysis', 'Liquidity, solvency, profitability and efficiency ratios.'],
          ['Partnership & Company Basics', 'Profit sharing, share capital basics.'],
        ],
        'hsc_finance': [
          ['Time Value of Money', 'Present/future value, compounding and discounting.'],
          ['Valuation of Bonds & Shares', 'Coupon bonds, dividend discount model, pricing.'],
          ['Capital Budgeting', 'NPV, IRR, payback period, profitability index.'],
          ['Risk & Return', 'Expected return, standard deviation, CAPM basics.'],
          ['Cost of Capital', 'WACC calculation from debt and equity sources.'],
          ['Banking & Financial Institutions', 'Functions of central/commercial banks, monetary policy.'],
        ],
        'hsc_business': [
          ['Nature of Business', 'Industry vs commerce, business objectives, ethics.'],
          ['Forms of Business Organisation', 'Sole trader, partnership, company, cooperative.'],
          ['Business Environment', 'Internal/external environment, PESTLE analysis.'],
          ['Marketing Management', '4Ps, segmentation, branding, distribution channels.'],
          ['Human Resource Management', 'Recruitment, training, motivation theories.'],
          ['Entrepreneurship', 'Creativity, innovation, business plan writing.'],
        ],
        'hsc_economics_c': [
          ['Basic Concepts of Economics', 'Scarcity, opportunity cost, production possibilities.'],
          ['Demand, Supply & Equilibrium', 'Laws of demand/supply, market equilibrium shifts.'],
          ['Elasticity', 'Price, income and cross elasticity of demand/supply.'],
          ['Production & Cost', 'Isoquants, marginal cost, economies of scale.'],
          ['Market Structures', 'Perfect competition, monopoly, oligopoly pricing.'],
          ['National Income', 'GDP, GNP, NNP measurement and growth.'],
        ],
        'hsc_history': [
          ['Ancient & Medieval Periods', 'Civilisations, empires, socio-political structures.'],
          ['British Period in Bengal', 'East India Company, revolts, reforms movement.'],
          ['Pakistan Period & Liberation War', '1947–1971 timeline, language movement, 1971 war.'],
          ['World Wars & Global Politics', 'Causes/effects of WWI & WWII, Cold War.'],
          ['Modern World Movements', 'Decolonisation, UN role, globalisation.'],
        ],
        'hsc_geography': [
          ['Physical Geography Fundamentals', 'Earth structure, rocks, landforms, climate elements.'],
          ['Climatology & Oceanography', 'Atmospheric circulation, ocean currents, tides.'],
          ['Geomorphology', 'River, glacial, coastal and aeolian landforms.'],
          ['Human Geography', 'Population, migration, settlement, urbanisation.'],
          ['Economic Geography', 'Agriculture, industry, trade and resource distribution.'],
          ['Bangladesh Geography', 'Physiography, hazards, planning and development.'],
        ],
        'hsc_civics': [
          ['Civics & Good Governance', 'Citizenship, rights/duties, transparency, accountability.'],
          ['State, Government & Democracy', 'Forms of government, constitution, separation of powers.'],
          ['Bangladesh Constitution', 'Fundamental principles, rights, organs of state.'],
          ['Local Government', 'Union parishad, upazila, city corporation functions.'],
          ['International Relations', 'Foreign policy, diplomacy, international organisations.'],
        ],
        'hsc_economics_a': [
          ['Basic Concepts of Economics', 'Scarcity, opportunity cost, production possibilities.'],
          ['Demand, Supply & Equilibrium', 'Laws of demand/supply, market equilibrium shifts.'],
          ['Elasticity', 'Price, income and cross elasticity of demand/supply.'],
          ['Production & Cost', 'Isoquants, marginal cost, economies of scale.'],
          ['Market Structures', 'Perfect competition, monopoly, oligopoly pricing.'],
          ['National Income', 'GDP, GNP, NNP measurement and growth.'],
        ],
        'hsc_socialwork': [
          ['Introduction to Social Work', 'Values, principles, fields of practice.'],
          ['Social Problems in Bangladesh', 'Poverty, unemployment, child labour, addiction.'],
          ['Social Welfare Programmes', 'Government and NGO welfare services.'],
          ['Community Development', 'Participation, organisation methods, leadership.'],
          ['Case Work & Group Work Methods', 'Help-seeking process, counselling basics.'],
        ],
      };

  // --------------------------------------------------------------- formulas
  static List<FormulaDef> _formulas() {
    final raw = _formulaRaw();
    final out = <FormulaDef>[];
    raw.forEach((chapterId, list) {
      for (var i = 0; i < list.length; i++) {
        out.add(FormulaDef(
          '${chapterId}_f${i + 1}',
          chapterId,
          list[i][0],
          list[i][1],
          list[i][2],
        ));
      }
    });
    // Guarantee at least one entry per chapter.
    for (final ch in allChapters) {
      if (!out.any((f) => f.chapterId == ch.id)) {
        out.add(FormulaDef(
          '${ch.id}_f1',
          ch.id,
          'Key points to remember',
          ch.summary,
          'Revise the summary, then practise previous years\' questions from this chapter.',
        ));
      }
    }
    return out;
  }

  static Map<String, List<List<String>>> _formulaRaw() => {
        'ssc_math_c1': [
          ['HCF × LCM relation', 'HCF(a,b) × LCM(a,b) = a × b', 'For two positive numbers a and b.'],
          ['Surd simplification', '√(a × b) = √a × √b', 'Valid for a, b ≥ 0.'],
        ],
        'ssc_math_c2': [
          ['Set operations', 'A ∪ B = {x : x ∈ A or x ∈ B}', 'Union = elements in either set. A ∩ B is common elements.'],
          ['Function value', 'f(x) = ax + b  ⇒  f(2) = 2a + b', 'Replace x by the given value.'],
        ],
        'ssc_math_c3': [
          ['Square of a sum', '(a + b)² = a² + 2ab + b²', 'a, b are algebraic terms.'],
          ['Difference of squares', 'a² − b² = (a + b)(a − b)', 'Useful for quick factorisation.'],
        ],
        'ssc_math_c4': [
          ['Laws of exponents', 'aᵐ × aⁿ = aᵐ⁺ⁿ ,  (aᵐ)ⁿ = aᵐⁿ', 'm, n are real numbers, a ≠ 0.'],
          ['Logarithm product rule', 'log(xy) = log x + log y', 'x, y > 0, base > 0 and ≠ 1.'],
        ],
        'ssc_math_c5': [
          ['Simultaneous equations', 'ax + by = c , px + qy = r', 'Solve by elimination or substitution.'],
        ],
        'ssc_math_c6': [
          ['Triangle angle sum', '∠A + ∠B + ∠C = 180°', 'In any Euclidean triangle.'],
          ['Pythagoras theorem', 'c² = a² + b²', 'c is the hypotenuse of a right triangle.'],
        ],
        'ssc_math_c7': [
          ['Construction reminder', 'Perpendicular bisector: equal arcs from both points', 'Compass arcs intersect at two points — join them.'],
        ],
        'ssc_math_c8': [
          ['Basic ratios', 'sin θ = opp/hyp , cos θ = adj/hyp , tan θ = opp/adj', 'θ = acute angle in a right triangle.'],
          ['Fundamental identity', 'sin²θ + cos²θ = 1', 'Holds for every angle θ.'],
        ],
        'ssc_math_c9': [
          ['Mean (grouped)', 'x̄ = Σfx / Σf', 'f = frequency, x = class midpoint.'],
          ['Median position', 'Median = value at (n+1)/2-th position', 'For ordered ungrouped data.'],
        ],
        'ssc_math_c10': [
          ['Circle area', 'A = πr² ,  Circumference = 2πr', 'r = radius.'],
          ['Simple probability', 'P(E) = favourable outcomes / total outcomes', 'For equally likely outcomes.'],
        ],
        'ssc_science_c2': [
          ['Average speed', 'v = distance / time', 'Distance in metres, time in seconds ⇒ m/s.'],
          ['Acceleration', 'a = (v − u) / t', 'u = initial velocity, v = final velocity.'],
        ],
        'ssc_science_c3': [
          ['Newton\'s second law', 'F = ma', 'F in newtons, m in kg, a in m/s².'],
          ['Weight', 'W = mg', 'g ≈ 9.8 m/s² on Earth.'],
        ],
        'ssc_science_c4': [
          ['Work done', 'W = F × s × cosθ', 'θ = angle between force and displacement.'],
          ['Kinetic energy', 'KE = ½mv²', 'm = mass, v = speed.'],
          ['Power', 'P = W / t', 'Power in watts = joules per second.'],
        ],
        'ssc_science_c7': [
          ['pH scale', 'pH = −log₁₀[H⁺]', 'pH < 7 acidic, = 7 neutral, > 7 alkaline.'],
        ],
        'ssc_science_c8': [
          ['Mirror formula', '1/f = 1/v + 1/u', 'Sign convention must be applied carefully.'],
        ],
        'ssc_science_c9': [
          ["Ohm's law", 'V = IR', 'V = potential difference, I = current, R = resistance.'],
          ['Series resistance', 'R = R₁ + R₂ + R₃', 'In a series combination.'],
          ['Parallel resistance', '1/R = 1/R₁ + 1/R₂', 'In a parallel combination.'],
        ],
        'ssc_ict_c3': [
          ['Binary place value', '(1011)₂ = 1×2³ + 0×2² + 1×2¹ + 1×2⁰ = 11', 'Weights are powers of 2 from the right.'],
          ['Number of states', 'n bits ⇒ 2ⁿ combinations', 'Example: 8 bits ⇒ 256 combinations.'],
        ],
        'ssc_english2_c3': [
          ['Adjective before noun', 'Determiner → Adjective → Noun', 'e.g. "a very useful book" — order matters in blanks.'],
        ],
        'hsc_physics_c1': [
          ['Dot product', 'A·B = AB cosθ', 'Result is a scalar.'],
          ['Cross product magnitude', '|A × B| = AB sinθ', 'Result is a vector along Â×B̂ direction.'],
        ],
        'hsc_physics_c2': [
          ["Newton's second law", 'F = dp/dt = ma (constant m)', 'p = momentum = mv.'],
          ['Centripetal force', 'Fc = mv² / r', 'r = radius of circular path.'],
          ['Projectile range', 'R = v₀² sin2θ / g', 'Flat ground, no air resistance.'],
        ],
        'hsc_physics_c3': [
          ['Work–energy theorem', 'W_net = ΔKE = ½mv₂² − ½mv₁²', 'Net work equals change in kinetic energy.'],
          ['Gravitational PE (near Earth)', 'PE = mgh', 'h measured from reference level.'],
        ],
        'hsc_physics_c4': [
          ["Newton's gravitation", 'F = G m₁m₂ / r²', 'G = 6.674×10⁻¹¹ N·m²/kg².'],
          ['Escape velocity', 'vₑ = √(2gR)', 'R = radius of the planet.'],
        ],
        'hsc_physics_c5': [
          ['SHM displacement', 'x = A sin(ωt + φ)', 'A = amplitude, ω = angular frequency.'],
          ['Period of simple pendulum', 'T = 2π√(l/g)', 'l = length of pendulum.'],
        ],
        'hsc_physics_c6': [
          ["Bernoulli's equation", 'P + ½ρv² + ρgh = constant', 'Along a streamline, steady incompressible flow.'],
          ["Pascal's law", 'P = F / A', 'Pressure transmitted equally in enclosed fluid.'],
        ],
        'hsc_physics_c7': [
          ['First law of thermodynamics', 'ΔU = Q − W', 'W = work done by the system.'],
          ['Carnot efficiency', 'η = 1 − T₂/T₁', 'T₁, T₂ in kelvin, T₁ > T₂.'],
        ],
        'hsc_physics_c8': [
          ['Electric field of point charge', 'E = kQ / r²', 'k = 8.99×10⁹ N·m²/C².'],
          ['Capacitance', 'C = Q / V', 'Parallel plate: C = ε₀A/d.'],
        ],
        'hsc_physics_c9': [
          ["Kirchhoff's junction rule", 'ΣI_in = ΣI_out', 'Charge is conserved at a junction.'],
          ['Electrical power', 'P = VI = I²R = V²/R', 'All forms are equivalent via Ohm\'s law.'],
        ],
        'hsc_physics_c10': [
          ['Lorentz force', 'F = q(E + v × B)', 'Magnetic part: F = qvB sinθ.'],
        ],
        'hsc_physics_c11': [
          ['Faraday\'s law', 'ε = −N dΦ/dt', 'Φ = magnetic flux through the loop.'],
          ['AC capacitive reactance', 'X_C = 1 / (ωC)', 'ω = 2πf.'],
        ],
        'hsc_physics_c12': [
          ['Lens formula', '1/f = 1/v − 1/u', 'Cartesian sign convention.'],
          ['Magnification', 'm = v / u', 'Negative sign means image is inverted.'],
        ],
        'hsc_physics_c13': [
          ['Young double slit fringe width', 'β = λD / d', 'D = screen distance, d = slit separation.'],
        ],
        'hsc_physics_c14': [
          ['Photon energy', 'E = hf = hc / λ', 'h = 6.626×10⁻³⁴ J·s.'],
          ['Photoelectric equation', 'hf = φ + KE_max', 'φ = work function of the metal.'],
        ],
        'hsc_chemistry_c5': [
          ['Ideal gas equation', 'PV = nRT', 'P in Pa, V in m³, T in K.'],
        ],
        'hsc_chemistry_c6': [
          ['Gibbs energy', 'ΔG = ΔH − TΔS', 'ΔG < 0 ⇒ spontaneous (at constant T, P).'],
        ],
        'hsc_chemistry_c7': [
          ['Equilibrium constant', 'Kc = [products] / [reactants] (with stoichiometry powers)', 'Solids are omitted from the expression.'],
          ['Reaction quotient', 'Q compared with Kc', 'Q < K ⇒ forward shift; Q > K ⇒ backward shift.'],
        ],
        'hsc_chemistry_c8': [
          ['Nernst equation', 'E = E° − (0.0591/n) log Q  (298 K)', 'Q = reaction quotient.'],
        ],
        'hsc_chemistry_c9': [
          ['Rate law', 'Rate = k[A]ᵐ[B]ⁿ', 'm, n are orders determined experimentally.'],
          ['Half-life (first order)', 't½ = ln2 / k', 'Independent of initial concentration.'],
        ],
        'hsc_chemistry_c10': [
          ['Degree of unsaturation', 'DoU = (2C + 2 + N − H − X) / 2', 'Counts rings + π bonds.'],
        ],
        'hsc_hmath_c1': [
          ['Inverse of 2×2 matrix', 'A⁻¹ = 1/(ad−bc) [[d, −b], [−c, a]]', 'For A = [[a,b],[c,d]], ad−bc ≠ 0.'],
          ["Cramer's rule", 'x = Dx / D ,  y = Dy / D', 'D = determinant of coefficients.'],
        ],
        'hsc_hmath_c2': [
          ['Dot product', 'a·b = a₁b₁ + a₂b₂ + a₃b₃', 'Zero iff vectors are perpendicular (non-zero).'],
        ],
        'hsc_hmath_c3': [
          ['Equation of a line (two-point)', '(y − y₁)/(y₂ − y₁) = (x − x₁)/(x₂ − x₁)', 'Slope m = (y₂−y₁)/(x₂−x₁).'],
          ['Distance point to line', 'd = |ax₁ + by₁ + c| / √(a² + b²)', 'Line: ax + by + c = 0.'],
        ],
        'hsc_hmath_c4': [
          ['Circle (centre form)', '(x − h)² + (y − k)² = r²', '(h, k) = centre, r = radius.'],
        ],
        'hsc_hmath_c5': [
          ['Permutation', 'ⁿPᵣ = n! / (n − r)!', 'Order matters.'],
          ['Combination', 'ⁿCᵣ = n! / (r!(n − r)!)', 'Order does not matter.'],
        ],
        'hsc_hmath_c6': [
          ['Binomial expansion', '(a + b)ⁿ = Σ ⁿCᵣ aⁿ⁻ʳ bʳ', 'Sum r = 0..n.'],
        ],
        'hsc_hmath_c10': [
          ['Power rule', 'd/dx [xⁿ] = n xⁿ⁻¹', 'n is any real number.'],
          ['Product rule', '(uv)\' = u\'v + uv\'', '—'],
        ],
        'hsc_hmath_c11': [
          ['∫ xⁿ dx', '∫ xⁿ dx = xⁿ⁺¹/(n+1) + C', 'Valid for n ≠ −1.'],
          ['Fundamental theorem', '∫ₐᵇ f(x) dx = F(b) − F(a)', 'F ′ = f.'],
        ],
        'hsc_hmath_c12': [
          ['De Moivre theorem', '(cosθ + i sinθ)ⁿ = cos nθ + i sin nθ', 'n is an integer (extends to rational with care).'],
          ['Modulus', '|z| = √(x² + y²)', 'z = x + iy.'],
        ],
        'hsc_accounting_c1': [
          ['Accounting equation', 'Assets = Liabilities + Owner\'s Equity', 'Must balance after every transaction.'],
        ],
        'hsc_finance_c1': [
          ['Future value', 'FV = PV (1 + r)ⁿ', 'Compound interest, n periods.'],
          ['Present value', 'PV = FV / (1 + r)ⁿ', 'Discounting back to today.'],
        ],
        'hsc_finance_c3': [
          ['NPV', 'NPV = Σ CFₜ/(1+r)ᵗ − Initial cost', 'NPV > 0 ⇒ accept the project.'],
        ],
        'hsc_finance_c4': [
          ['CAPM', 'E(R) = Rf + β(E(Rm) − Rf)', 'β measures systematic risk.'],
        ],
        'hsc_ict_c3': [
          ['Boolean absorption', 'A + AB = A', 'Also: A(A + B) = A.'],
          ['De Morgan\'s laws', '(A·B)\' = A\' + B\' ,  (A+B)\' = A\'·B\'', 'Complement of AND/OR.'],
        ],
        'hsc_ict_c5': [
          ['Loop reminder', 'for (i = 0; i < n; i++) { } runs n times', 'Init, condition, increment order in C.'],
        ],
        'ssc_bangla2_c2': [
          ['কারক চেনার সূত্র', 'ক্রিয়ার সাথে প্রশ্ন: কে? (কর্তা) কাকে? (কর্ম) কীসে/কোথায়? (অধিকরণ)', 'প্রশ্ন করে উত্তর মিলিয়ে কারক নির্ণয় করো।'],
        ],
        'ssc_bangla2_c3': [
          ['সমাসের মূল সূত্র', 'পূর্বপদ + উত্তরপদ = সমস্তপদ', 'অর্থ প্রাধান্য দেখে প্রকার নির্ধারণ করো।'],
        ],
        'ssc_english1_c3': [
          ['Verb tense cue', 'Signal words decide the tense', 'e.g. "yesterday" → past tense in blanks.'],
        ],
        'ssc_english2_c1': [
          ['Present simple frame', 'Subject + V1 (+ s/es for 3rd person)', 'Habits and universal truths.'],
          ['Present perfect frame', 'Subject + have/has + V3', 'Past action with present result.'],
        ],
        'ssc_english2_c2': [
          ['Narration change', 'Present → Past (reporting verb past)', 'e.g. "I am" → he was. Time words shift: now → then.'],
        ],
      };
}
