//
//  PersonalityTest.swift
//  prj3_Friends_App
//
//  Created by Seraphina Waider on 05.11.24.
//
import SwiftUI

enum CharacterResult: String {
    case Rachel, Chandler, Phoebe, Ross, Monica, Joey, Unknown 
}

struct QuizQuestion {
    let question: String
    let options: [String]
}

class QuizViewModel: ObservableObject {
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswers = [Int?]()
    @Published var result: String? = nil
    private var quizQuestions: [QuizQuestion] = []
    
    static let questions: [QuizQuestion] = [
        QuizQuestion(question: "What annoys you the most?", options: [
                   "Somebody being really messy", "People taking my food", "When people don’t believe in science",
                   "My brother and sister", "Someone saying “We are on a break”", "An annoying laugh"
               ]),
               QuizQuestion(question: "If you could live anywhere, where would you choose?", options: [
                   "London", "Paris", "New York", "Yemen", "Somewhere with great cheese", "Anywhere, I don’t mind"
               ]),
               QuizQuestion(question: "What job would you like to do one day?", options: [
                   "Anything that involves shopping", "Be a scientist", "I don’t know, but volunteering would be cool",
                   "I am not sure - stop asking me", "A chef", "I want to be famous"
               ]),
               QuizQuestion(question: "What do you do for a job?", options: [
                   "I work in fashion", "I’m a chef", "I’m a successful actor", "No one really knows",
                   "I work with bones", "Coffee shop rock star"
               ]),
               QuizQuestion(question: "What’s your favorite color?", options: [
                   "Green", "Purple", "Peach", "Blue", "Red", "Salmon"
               ]),
               QuizQuestion(question: "Pick a power", options: [
                   "Invisibility", "Time travel", "The ability to magically write hit songs", "Super strength",
                   "The ability to fly", "Teleportation", "The ability to read minds", "The ability to breathe underwater",
                   "Night vision" , "Speak all languages" , "Remember everyting you have ever seen" , "Speak to animals" , "Super flexibillity"
               ]),
               QuizQuestion(question: "When you are late for work…", options: [
                   "You jump out of bed and feign the death of a distant relative over the phone as you speed through traffic.",
                   "You slump out of bed and prepare a nice breakfast before heading out. You are already late anyway.",
                   "You show up to work and act like you were never late in the first place.",
                   "You call in sick. Don’t forget to throw in a cough or two between words.",
                   "You quickly get ready and grab some coffee on the way, knowing a little caffeine will help you face the inevitable 'You're late' stares." ,
                   "You send a quick apology text to your boss, blaming traffic, then take a deep breath and walk in calmly, pretending you meant to be fashionably late."
               ]),
               QuizQuestion(question: "What years of your life do you consider to be your prime?", options: [
                   "Childhood years", "High school years", "College years", "Adult years" , "My future years—I'm saving the best for last." , "Every year—I believe each one brings something new to appreciate."
               ]),
               QuizQuestion(question: "If you found a box of baby rats, what are you more likely to do?", options: [
                   "Take them home and care for them until they grow up and can be released",
                   "Freak out", "Take them to a rescue center", "Pretend I never saw them" , "Call a friend who loves animals and let them handle it." , "Snap a quick photo and then carefully walk away, hoping nature will take care of things."
               ]),
               QuizQuestion(question: "What pet would you want to have?", options: [
                   "Monkey", "Chicken", "Duck", "Cat", "Tarantula", "No animals"
               ]),
               QuizQuestion(question: "What is your relationship with your siblings?", options: [
                   "They always come over", "Hate them", "I do not have any", "I have a lot and I love them all",
                   "Fine", "I always come over to their houses"
               ]),
               QuizQuestion(question: "What is your relationship with your parents?", options: [
                   "I don’t know them", "They criticize me all the time", "I’m daddy’s little girl/boy", "Very bad",
                   "Fine", "I’m the perfect child"
               ]),
               QuizQuestion(question: "What is your biggest dating ick?", options: [
                   "When they are clingy", "When they have no sense of humor", "When they have no manners",
                   "When they are not ambitious", "When they ask to split the bill", "Honestly, I don’t get the ick"
               ]),
               QuizQuestion(question: "What level of competition do you enjoy the most?", options: [
                   "Competing against friends and family", "Competition against strangers and trying to show them you have some skills",
                   "Competition with yourself, you’ll never lose", "Watching from the sidelines" , "Competing in a team setting—there’s strength in numbers." , "High-stakes competition; the bigger the challenge, the better."
               ]),
               QuizQuestion(question: "What is the right amount of times to marry?", options: [
                   "Never", "One time, for a lifetime", "Two times", "Three times", "Four times", "As often as you want"
               ]),
                QuizQuestion(question: " How would your friends describe your role in the group?", options: [
                    " The organizer who keeps everyone together. ", "The one who always makes everyone laugh.", "The free spirit who’s up for anything.", "The stylish one who gives the best advice.", "The loyal friend who’d do anything for you.", "The one who has an answer to almost any question."
                ]),
                QuizQuestion(question: "What’s your reaction to a sudden change of plans?", options: [
                    "Rework the plan until it’s back on track.","Go with the flow and make it an adventure. ", " Crack a joke to lighten the mood.", "Get a little flustered but adapt.", "Get excited for the unexpected." , "Try to understand why things changed and then adjust. "
                ]),
                QuizQuestion(question: "What’s your favorite type of movie?", options: [
                    "Action-packed or sports movies.", "Romantic comedies or chick flicks.", "Documentaries or anything educational.", "Horror or suspenseful movies.", "Heartwarming, feel-good movies.", "Classic dramas or award-winning films. "
                ]),
            QuizQuestion(question: " How do you feel about kids?", options: [
                "I love kids and would like to have a few someday.", "I like kids, but I’m still figuring out if it’s for me.", "I’m good with kids, but I see myself more as the fun aunt/uncle.", "Kids are great, but I’m not in a rush.", "I’d be open to having kids if it’s right with the person I’m with.", "I love the idea of having kids and passing on my knowledge."
            ]),
            QuizQuestion(question: "What’s your ideal Saturday night?", options: [
                "Hosting a dinner party for friends.", "Going out to a trendy spot or event.", "Catching a stand-up show or watching a comedy special.", "Seeing a play or listening to live music.", "Going out to eat or catching a game with friends.", "Exploring a museum or watching a new documentary."
            ])
        
           ]
           
    let answerKeys: [[CharacterResult]] = [
            [.Chandler, .Monica, .Ross, .Phoebe, .Rachel, .Joey], // What annoys you the most?
            
            [.Ross, .Rachel, .Phoebe, .Chandler, .Joey, .Monica], // If you could live anywhere, where would you choose?
            [.Rachel, .Ross, .Phoebe, .Chandler, .Monica, .Joey], // What job would you like to do one day?
            [.Rachel, .Monica, .Joey, .Chandler, .Ross, .Phoebe], // What do you do for a job?
            [.Ross, .Phoebe, .Rachel, .Joey, .Chandler, .Monica], // What’s your favorite color?
            [.Phoebe, .Ross, .Phoebe, .Chandler, .Joey, .Monica, .Ross, .Joey, .Rachel, .Chandler, .Monica, .Rachel], // Pick a power
            [.Monica, .Phoebe, .Rachel, .Chandler, .Monica, .Ross], // When you are late for work…
            [.Joey, .Rachel, .Ross, .Monica, .Chandler , .Phoebe], // What years of your life do you consider to be your prime?
            [.Joey, .Rachel, .Phoebe, .Chandler, .Ross, .Monica], // If you found a box of baby rats, what are you more likely to do?
            [.Ross, .Chandler, .Joey, .Monica, .Rachel, .Phoebe], // What pet would you want to have?
            [.Ross, .Chandler, .Phoebe, .Rachel, .Monica, .Joey], // Relationship with your siblings
            [.Phoebe, .Chandler, .Rachel, .Ross, .Monica, .Joey], // Relationship with your parents
            [.Chandler, .Phoebe, .Monica, .Rachel, .Ross, .Joey], // Biggest dating ick
            [.Monica, .Ross, .Rachel, .Phoebe, .Joey, .Chandler], // Competition level preference
            [.Joey, .Chandler, .Rachel, .Monica, .Ross, .Phoebe], // Right amount of times to marry
            [.Monica, .Chandler, .Phoebe, .Rachel, .Joey, .Ross], //role in a group
            [.Monica, .Phoebe, .Chandler, .Rachel, .Joey, .Ross], //reaction to sudden chnge of plan
            [.Joey, .Rachel, .Ross, .Chandler, .Phoebe, .Monica], //favorite movie typ
            [.Monica, .Rachel, .Phoebe, .Chandler, .Joey, .Ross], //feel about kids
            [.Monica, .Rachel, .Chandler, .Phoebe, .Joey, .Ross] //ideal saturday night
        ]
    
    init() {
        quizQuestions = Array(Self.questions.shuffled().prefix(15))
        selectedAnswers = [Int?](repeating: nil, count: quizQuestions.count)
    }
        
        var currentQuestion: QuizQuestion {
            quizQuestions[currentQuestionIndex]
        }
        
        var isLastQuestion: Bool {
            currentQuestionIndex == quizQuestions.count - 1
        }
        
        // Function to track selected answer and progress to the next question
        func selectAnswer(_ answerIndex: Int) {
            selectedAnswers[currentQuestionIndex] = answerIndex
        }
        
        func nextQuestion() {
            if isLastQuestion {
                calculateResult()
            } else {
                currentQuestionIndex += 1
            }
        }
        
        // Calculate the result based on selected answers
        func calculateResult() {
            var scores: [CharacterResult: Int] = [
                .Rachel: 0, .Chandler: 0, .Phoebe: 0, .Ross: 0, .Monica: 0, .Joey: 0
            ]
            
            // Iterate over each selected answer and add a score for the associated character
            for (questionIndex, answerIndex) in selectedAnswers.enumerated() {
                if let answerIndex = answerIndex,
                   questionIndex < answerKeys.count,
                   answerIndex < answerKeys[questionIndex].count {
                    
                    let character = answerKeys[questionIndex][answerIndex]
                    scores[character, default: 0] += 1
                }
            }
            
            // Find the character with the highest score
            /*var topCharacter: CharacterResult = .Unknown
            var highestScore = 0

            for (character, score) in scores {
                if score > highestScore {
                    highestScore = score
                    topCharacter = character
                }
            }*/

            result = (scores.max(by: { $0.value < $1.value })?.key ?? .Unknown).rawValue
        }
    }
    // Question Screen
struct QuestionView: View {
    @ObservedObject var viewModel: QuizViewModel
    
    var body: some View {
        ScrollView { // Embed the content in a ScrollView
            VStack(spacing: 20) {
                Text(viewModel.currentQuestion.question)
                    .font(.title2)
                    .bold()
                    .multilineTextAlignment(.center)
                    .padding(.top) // Optional: Add padding for better spacing
                
                ForEach(viewModel.currentQuestion.options.indices, id: \.self) { index in
                    Button(action: {
                        viewModel.selectAnswer(index)
                        viewModel.nextQuestion()
                    }) {
                        Text(viewModel.currentQuestion.options[index])
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                ProgressView(value: Double(viewModel.currentQuestionIndex + 1), total: Double(QuizViewModel.questions.count))
                    .padding()
            }
            .padding(.horizontal) // Optional: Add horizontal padding to avoid content touching screen edges
            .animation(.easeInOut, value: viewModel.currentQuestionIndex)
        }
        .scrollIndicators(.visible)
    }
}


    // Result Screen
    struct ResultView: View {
        let result: CharacterResult.RawValue
        
        var body: some View {
            VStack(spacing: 20) {
                Text("You Are Most Like...")
                    .font(.title)
                    .bold()
                
                Text(result)
                    .font(.system(size: 40))
                    .bold()
                    .foregroundColor(.purple)
                
                Text("Take the quiz again to see if you match a different character!")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
