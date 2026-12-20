// Content shared with jaguarshq.com (Train & Fuel and School Advisory pages).
// Generated from the website's quick facts so both stay in step.

import Foundation

struct Tip: Identifiable { let id = UUID(); let title: String; let detail: String
    init(_ t: String, _ d: String) { title = t; detail = d } }
struct Step: Identifiable { let id = UUID(); let when: String; let title: String; let detail: String
    init(_ w: String, _ t: String, _ d: String) { when = w; title = t; detail = d } }
struct Stat: Identifiable { let id = UUID(); let value: String; let label: String
    init(_ v: String, _ l: String) { value = v; label = l } }

enum Content {
    static let train: [Tip] = [
        Tip("Warm up every time", "8 to 10 minutes of jogging, skips and moving stretches before you lift or run. Cold muscles get hurt."),
        Tip("Form before weight", "Add weight only when every rep looks the same. If your form breaks down, the set is over."),
        Tip("Lift 3 days a week", "Push, pull and legs, with a rest or light day between hard days. More is not always better."),
        Tip("Leave 1 or 2 reps in the tank", "Finish each set feeling like you could do one or two more. No max-outs without a coach watching."),
        Tip("Sprint short and rest long", "Speed work is 10 to 30 yard bursts at full effort with full rest between. Tired sprints don't build speed."),
        Tip("Sleep 8 to 10 hours", "Muscles grow while you sleep, not while you lift. Phones down 30 minutes before bed."),
        Tip("Sore is fine, pain is not", "Normal soreness fades in a day or two. Sharp pain, a pop or swelling means stop and tell a coach and your parents.")
    ]
    static let fuel: [Tip] = [
        Tip("Eat every 3 to 4 hours", "Aim for 5 to 7 meals and snacks a day. Never train on an empty tank."),
        Tip("Protein at every meal", "Eggs, chicken, fish, beans, Greek yogurt or milk at breakfast, lunch and dinner helps muscles recover and grow."),
        Tip("Build a power plate", "Protein, a carb like rice, pasta or potatoes, and fruit or veggies on every plate."),
        Tip("Check your pee", "Pale yellow means you're drinking enough. Dark yellow means drink more water now."),
        Tip("Water first", "Sip water all day and before, during and after practice. Save sports drinks for long, hot or double sessions."),
        Tip("Skip energy drinks", "Too much caffeine and sugar for growing athletes. They can mess with your heart rate and your sleep."),
        Tip("Food before supplements", "Real food comes first. Talk to your parents and a doctor before trying any powder or pill.")
    ]
    static let fuelClock: [Step] = [
        Step("3-4 hrs before", "Big meal", "Carbs, lean protein and some veggies. Example: chicken, rice and broccoli."),
        Step("1 hr before", "Light snack", "Easy to digest. Example: a banana, crackers or a granola bar, plus water."),
        Step("During", "Sip water", "A few gulps every timeout and break. Sports drink only if it's hot or a long day."),
        Step("Within 1 hr after", "Refuel", "Protein plus carbs. Example: chocolate milk and a turkey sandwich.")
    ]
    static let trainStats: [Stat] = [
        Stat("3", "Lift days a week"),
        Stat("5-7", "Meals and snacks a day"),
        Stat("8-10", "Hours of sleep"),
        Stat("1", "Full rest day minimum")
    ]
    static let school: [Tip] = [
        Tip("Grades count from day one", "Colleges and the NCAA look at every grade starting in 9th grade. Freshman year is not a warm-up."),
        Tip("Know your core courses", "The NCAA only counts approved core classes. Ask your counselor for your school's list on eligibilitycenter.org."),
        Tip("Follow the 10/7 rule", "For Division I, finish 10 core classes before senior year, with 7 of them in English, math or science. Those grades lock in."),
        Tip("Hit the GPA floor, then beat it", "Division I needs at least a 2.3 core GPA and Division II a 2.2. Coaches want to see a lot higher than the minimum."),
        Tip("Practice the SAT for free", "Take the PSAT, then use the full practice tests in College Board's free Bluebook app before the real SAT."),
        Tip("Ask for help early", "Go to office hours and tutoring the first week a grade slips, not the last. Coaches check grades too.")
    ]
    static let college: [Tip] = [
        Tip("Register with the NCAA", "Create your Eligibility Center account at eligibilitycenter.org. Sophomore year is a good time to start."),
        Tip("June 15 after 10th grade", "That's when Division I men's basketball coaches can start calling, texting and making offers. A verbal offer is not a contract."),
        Tip("Every level is a real path", "D1, D2, D3, NAIA and JUCO all lead to a degree. The best fit is where you'll play and graduate."),
        Tip("Keep your film fresh", "Update your highlight video every season. Put your best plays in the first 30 seconds."),
        Tip("Email coaches yourself", "Send your film, grades, height, position and schedule. Short, polite and personal beats a mass email."),
        Tip("File the FAFSA early", "The 2027-28 FAFSA is open now for students starting college in fall 2027. Some aid runs out, so seniors should file soon.")
    ]
    static let roadmap: [Step] = [
        Step("9th grade", "Start strong", "Learn your core classes, keep your grades up and get involved in school."),
        Step("10th grade", "Get on the radar", "Take the PSAT, register with the NCAA and make your first highlight film."),
        Step("11th grade", "Get seen", "Take the SAT or ACT, email coaches, go to camps and visit campuses."),
        Step("12th grade", "Make it official", "Apply, file the FAFSA, pick your school and send your final transcript to the NCAA.")
    ]
    static let schoolStats: [Stat] = [
        Stat("100%", "Jaguars graduation rate"),
        Stat("16", "NCAA core courses"),
        Stat("2.3", "D1 minimum core GPA"),
        Stat("June 15", "D1 calls can start after 10th grade")
    ]

    static let checklist: [String: [String]] = [
        "9th grade": ["Get my school's NCAA core course list from my counselor", "Keep every grade at a B or better", "Join a club or activity besides basketball", "Make a study schedule with my coach"],
        "10th grade": ["Take the PSAT", "Register at eligibilitycenter.org", "Make my first highlight video", "Go to one college camp or showcase"],
        "11th grade": ["Take the SAT or ACT", "Email 10 college coaches my film and grades", "Visit at least two campuses", "Finish 10 core classes before senior year (7 in English, math or science)"],
        "12th grade": ["Apply to colleges", "File the FAFSA", "Pick my school", "Send my final transcript to the NCAA"]
    ]
}
