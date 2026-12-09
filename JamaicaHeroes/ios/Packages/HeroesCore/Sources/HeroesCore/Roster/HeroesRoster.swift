import Foundation

/// Jamaica's seven National Heroes. See docs/content-sources.md for the story audit.
/// Copied verbatim from core/.../HeroesRoster.kt — do not paraphrase.
public enum HeroesRoster {
    public static let all: [Hero] = [
        Hero(
            id: "nanny",
            name: "Nanny",
            title: "Nanny of the Maroons",
            heroine: true,
            keyMessage: "Being brave and caring for your people makes you strong.",
            badgeSymbol: "🪶",
            badgeName: "Freedom Feather",
            accentARGB: 0xFF1B7A3D,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "In the early 1700s, Nanny led the Windward Maroons in the mountains of eastern Jamaica.",
                    captionPat: "Inna di early 1700s, Nanny did lead di Windward Maroons inna di mountain dem a eastern Jamaica.",
                    symbol: "🌍",
                    backdrop: .jungle
                ),
                HeroScene(
                    page: 2,
                    captionEng: "Some Maroons had freed themselves from slavery. They and their families made homes in the mountains.",
                    captionPat: "Some a di Maroons did free demself from slavery. Dem an dem family build home inna di mountain dem.",
                    symbol: "⛓️",
                    backdrop: .sea
                ),
                HeroScene(
                    page: 3,
                    captionEng: "When British soldiers came into the mountains, Nanny helped the Maroons defend their homes and stay free.",
                    captionPat: "When British soldier come up inna di mountain dem, Nanny help di Maroons defend dem home an stay free.",
                    symbol: "⛰️",
                    backdrop: .blueMountains
                ),
                HeroScene(
                    page: 4,
                    captionEng: "Nanny was a symbol of strength for her people. Jamaica honours her as its National Heroine.",
                    captionPat: "Nanny did give har people strength. Jamaica honour har as wi National Heroine.",
                    symbol: "🍃",
                    backdrop: .jungle
                )
            ]
        ),
        Hero(
            id: "sharpe",
            name: "Samuel Sharpe",
            title: "Samuel Sharpe",
            heroine: false,
            keyMessage: "Speaking up for what is right can change a whole country.",
            badgeSymbol: "⭐",
            badgeName: "Justice Star",
            accentARGB: 0xFFC0392B,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "Samuel Sharpe was a Baptist deacon in Montego Bay. He was enslaved, and he believed everyone should be free.",
                    captionPat: "Samuel Sharpe did a Baptist deacon a Montego Bay. People did enslave him, an him believe seh everybody fi free.",
                    symbol: "📖",
                    backdrop: .church
                ),
                HeroScene(
                    page: 2,
                    captionEng: "At Christmas in 1831, Sharpe planned a strike. Enslaved people would stop work to ask for better treatment and freedom.",
                    captionPat: "A Christmas time inna 1831, Sharpe plan a strike. Di people weh dem did enslave woulda stop work fi ask fi betta treatment an freedom.",
                    symbol: "🕌",
                    backdrop: .church
                ),
                HeroScene(
                    page: 3,
                    captionEng: "The strike was meant to be peaceful. It grew into an uprising called the Christmas Rebellion.",
                    captionPat: "Di strike did fi be peaceful. It grow into a big uprising weh wi call di Christmas Rebellion.",
                    symbol: "🗣️",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 4,
                    captionEng: "The uprising helped bring slavery to an end in Jamaica. Jamaica honours Samuel Sharpe for standing up for freedom.",
                    captionPat: "Di uprising help bring slavery to a end a Jamaica. Jamaica honour Samuel Sharpe fi stand up fi freedom.",
                    symbol: "🤝",
                    backdrop: .plantation
                )
            ]
        ),
        Hero(
            id: "garvey",
            name: "Marcus Garvey",
            title: "Marcus Mosiah Garvey",
            heroine: false,
            keyMessage: "Be proud of who you are. Dream big dreams.",
            badgeSymbol: "👑",
            badgeName: "Dream Crown",
            accentARGB: 0xFF14110F,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "Marcus Mosiah Garvey was born in St Ann's Bay, Jamaica. His ideas reached people in many countries.",
                    captionPat: "Marcus Mosiah Garvey born a St Ann's Bay, Jamaica. Him idea reach people inna plenty country.",
                    symbol: "📚",
                    backdrop: .school
                ),
                HeroScene(
                    page: 2,
                    captionEng: "He started the Universal Negro Improvement Association in Jamaica in 1914. It brought people together.",
                    captionPat: "Him start di Universal Negro Improvement Association a Jamaica inna 1914. It bring people together.",
                    symbol: "🚢",
                    backdrop: .harbour
                ),
                HeroScene(
                    page: 3,
                    captionEng: "He encouraged Black people to be proud of who they were, work together and stand up for equal rights.",
                    captionPat: "Him encourage Black people fi proud a who dem be, work together an stand up fi equal rights.",
                    symbol: "📰",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 4,
                    captionEng: "Garvey helped start a shipping company called the Black Star Line. He hoped its ships would take people to Africa.",
                    captionPat: "Garvey help start a shipping company name di Black Star Line. Him hope di ship dem woulda carry people go Africa.",
                    symbol: "🌟",
                    backdrop: .parade
                )
            ]
        ),
        Hero(
            id: "gordon",
            name: "George William Gordon",
            title: "George William Gordon",
            heroine: false,
            keyMessage: "If you have more, share it and speak for those who have less.",
            badgeSymbol: "⚖️",
            badgeName: "Kind Heart Medal",
            accentARGB: 0xFF2E86C1,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "George William Gordon was born in Jamaica. His mother was enslaved, and he grew up to become a businessman.",
                    captionPat: "George William Gordon born a Jamaica. People did enslave him mada, an him grow up fi become a businessman.",
                    symbol: "💼",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 2,
                    captionEng: "He joined Jamaica's House of Assembly, where people discussed and made laws.",
                    captionPat: "Him join Jamaica's House of Assembly, weh people talk bout law an make law.",
                    symbol: "👥",
                    backdrop: .village
                ),
                HeroScene(
                    page: 3,
                    captionEng: "He spoke up for poor Jamaicans who were being treated unfairly. He supported Paul Bogle, a leader in St Thomas.",
                    captionPat: "Him speak up fi poor Jamaican weh people did a treat unfair. Him support Paul Bogle, a leader a St Thomas.",
                    symbol: "🏛️",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 4,
                    captionEng: "Jamaica remembers George William Gordon for standing up for people who were treated unfairly.",
                    captionPat: "Jamaica memba George William Gordon fi stand up fi people weh did get treat unfair.",
                    symbol: "❤️",
                    backdrop: .parade
                )
            ]
        ),
        Hero(
            id: "bogle",
            name: "Paul Bogle",
            title: "Paul Bogle",
            heroine: false,
            keyMessage: "Fairness is worth standing up for, together.",
            badgeSymbol: "🕊️",
            badgeName: "Freedom Bell",
            accentARGB: 0xFFB9770E,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "Paul Bogle was a Baptist deacon in Stony Gut, a village in St Thomas, Jamaica.",
                    captionPat: "Paul Bogle did a Baptist deacon a Stony Gut, a village inna St Thomas, Jamaica.",
                    symbol: "🌾",
                    backdrop: .village
                ),
                HeroScene(
                    page: 2,
                    captionEng: "Even after slavery ended, many people were poor and treated unfairly. Paul Bogle spoke up about it.",
                    captionPat: "Even afta slavery done, whole heap a people did poor an get treat unfair. Paul Bogle speak up bout it.",
                    symbol: "💪",
                    backdrop: .plantation
                ),
                HeroScene(
                    page: 3,
                    captionEng: "On 11 October 1865, he led a march to the courthouse in Morant Bay.",
                    captionPat: "Pon di eleventh a October inna 1865, him lead a march go a courthouse a Morant Bay.",
                    symbol: "🏛️",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 4,
                    captionEng: "The march was part of the Morant Bay Rebellion. Jamaica honours Paul Bogle for standing up for justice.",
                    captionPat: "Di march did part a di Morant Bay Rebellion. Jamaica honour Paul Bogle fi stand up fi justice.",
                    symbol: "💵",
                    backdrop: .parade
                )
            ]
        ),
        Hero(
            id: "manley",
            name: "Norman Manley",
            title: "Norman Washington Manley",
            heroine: false,
            keyMessage: "Learning hard and using your brain can lift a whole nation.",
            badgeSymbol: "📜",
            badgeName: "Nation Builder Scroll",
            accentARGB: 0xFF6C3483,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "Norman Washington Manley was a Jamaican lawyer. A lawyer helps people understand and use the law.",
                    captionPat: "Norman Washington Manley did a Jamaican lawyer. A lawyer help people understand di law an use it.",
                    symbol: "🏅",
                    backdrop: .school
                ),
                HeroScene(
                    page: 2,
                    captionEng: "In 1938, he helped start the People's National Party. He wanted more Jamaicans to have a say in how the country was run.",
                    captionPat: "Inna 1938, him help start di People's National Party. Him want more Jamaican fi have a say inna how di country run.",
                    symbol: "⚖️",
                    backdrop: .courtroom
                ),
                HeroScene(
                    page: 3,
                    captionEng: "He worked for all adults in Jamaica to have the right to vote. Voting lets people choose their leaders.",
                    captionPat: "Him work fi all grown people a Jamaica get di right fi vote. When people vote, dem pick dem leader.",
                    symbol: "🗳️",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 4,
                    captionEng: "Before independence, he led Jamaica's government as Premier. He helped Jamaica get ready to govern itself.",
                    captionPat: "Before independence, him lead Jamaica's government as Premier. Him help Jamaica get ready fi govern itself.",
                    symbol: "🇯🇲",
                    backdrop: .parade
                )
            ]
        ),
        Hero(
            id: "bustamante",
            name: "Alexander Bustamante",
            title: "Sir Alexander Bustamante",
            heroine: false,
            keyMessage: "Standing together gives workers a strong voice.",
            badgeSymbol: "🔧",
            badgeName: "Labour Wrench",
            accentARGB: 0xFFCB4335,
            scenes: [
                HeroScene(
                    page: 1,
                    captionEng: "Sir Alexander Bustamante spoke up for workers in Jamaica. He wanted better pay and fair treatment for them.",
                    captionPat: "Sir Alexander Bustamante speak up fi worker a Jamaica. Him want better pay an fair treatment fi dem.",
                    symbol: "🏠",
                    backdrop: .village
                ),
                HeroScene(
                    page: 2,
                    captionEng: "He led the Bustamante Industrial Trade Union. In a trade union, workers join together to speak up for what they need.",
                    captionPat: "Him lead di Bustamante Industrial Trade Union. Inna a trade union, worker join up fi speak up fi weh dem need.",
                    symbol: "💬",
                    backdrop: .townSquare
                ),
                HeroScene(
                    page: 3,
                    captionEng: "In 1962, Jamaica became independent. That meant the country could govern itself.",
                    captionPat: "Inna 1962, Jamaica become independent. Dat mean di country coulda govern itself.",
                    symbol: "🤝",
                    backdrop: .plantation
                ),
                HeroScene(
                    page: 4,
                    captionEng: "Sir Alexander Bustamante became the first prime minister of independent Jamaica.",
                    captionPat: "Sir Alexander Bustamante become di first prime minister a independent Jamaica.",
                    symbol: "🎉",
                    backdrop: .parade
                )
            ]
        )
    ]

    public static var count: Int { all.count }

    public static var totalBadges: Int { all.count }

    public static func hero(byId id: String) -> Hero? {
        all.first { $0.id == id }
    }

    public static func requireHero(_ id: String) -> Hero {
        guard let hero = hero(byId: id) else {
            fatalError("Unknown hero id: \(id)")
        }
        return hero
    }
}
