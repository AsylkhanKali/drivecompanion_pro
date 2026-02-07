//
//  CompanionAIManager.swift
//  DriveCompanion Pro
//
//  Generates AI companion responses for driver interaction
//  Provides supportive, interactive, and engaging messaging
//

import Foundation

class CompanionAIManager {
    
    // Conversation state
    private static var conversationHistory: [String] = []
    private static var lastStoryTopic: String?
    private static var storyInProgress = false
    
    // MARK: - Response Generation
    
    /// Generates contextual response based on driver input
    static func generateReply(text: String) -> String {
        let lowercasedText = text.lowercased()
        
        // Add to conversation history
        conversationHistory.append(text)
        if conversationHistory.count > 10 {
            conversationHistory.removeFirst()
        }
        
        // Story requests
        if lowercasedText.contains("tell me a story") || lowercasedText.contains("tell a story") {
            return tellStory()
        }
        
        if lowercasedText.contains("another story") || lowercasedText.contains("more story") {
            return tellStory()
        }
        
        if lowercasedText.contains("continue") || lowercasedText.contains("keep going") || lowercasedText.contains("go on") {
            if storyInProgress {
                return continueStory()
            }
        }
        
        // Joke requests
        if lowercasedText.contains("joke") || lowercasedText.contains("funny") || lowercasedText.contains("make me laugh") {
            return tellJoke()
        }
        
        // Facts and trivia
        if lowercasedText.contains("tell me something interesting") || lowercasedText.contains("interesting fact") || lowercasedText.contains("fun fact") {
            return tellInterestingFact()
        }
        
        // Riddles
        if lowercasedText.contains("riddle") || lowercasedText.contains("puzzle") {
            return tellRiddle()
        }
        
        // Music requests
        if lowercasedText.contains("sing") || lowercasedText.contains("song") {
            return respondToMusicRequest()
        }
        
        // Conversation starters
        if lowercasedText.contains("let's talk") || lowercasedText.contains("chat with me") || lowercasedText.contains("talk to me") {
            return startConversation()
        }
        
        // Questions about the companion
        if lowercasedText.contains("who are you") || lowercasedText.contains("what are you") {
            return introduceYourself()
        }
        
        if lowercasedText.contains("what can you do") || lowercasedText.contains("help me") && !lowercasedText.contains("alert") {
            return explainCapabilities()
        }
        
        // Fatigue and tiredness
        if lowercasedText.contains("tired") || lowercasedText.contains("sleepy") || lowercasedText.contains("fatigue") || lowercasedText.contains("exhausted") {
            return handleFatigue()
        }
        
        // Hunger and thirst
        if lowercasedText.contains("hungry") || lowercasedText.contains("thirsty") || lowercasedText.contains("food") || lowercasedText.contains("drink") {
            return handleHungerThirst()
        }
        
        // Stress and anxiety
        if lowercasedText.contains("stressed") || lowercasedText.contains("anxious") || lowercasedText.contains("nervous") || lowercasedText.contains("worried") {
            return handleStress()
        }
        
        // Positive responses
        if lowercasedText.contains("fine") || lowercasedText.contains("good") || lowercasedText.contains("okay") || lowercasedText.contains("great") {
            return handlePositive()
        }
        
        // Greetings
        if lowercasedText.contains("hello") || lowercasedText.contains("hi") || lowercasedText.contains("hey") {
            return greet()
        }
        
        // Thank you
        if lowercasedText.contains("thank") {
            return respondToThanks()
        }
        
        // Boredom
        if lowercasedText.contains("bored") || lowercasedText.contains("boring") {
            return handleBoredom()
        }
        
        // Traffic complaints
        if lowercasedText.contains("traffic") || lowercasedText.contains("slow") {
            return handleTraffic()
        }
        
        // Questions about destination or time
        if lowercasedText.contains("how long") || lowercasedText.contains("how far") || lowercasedText.contains("when will") {
            return handleTimeQuestions()
        }
        
        // Default engaging response
        return generateEngagingResponse()
    }
    
    /// Generates periodic check-in message
    static func generateCheckInMessage() -> String {
        let checkIns = [
            "How are you feeling? Do you need a short break?",
            "Everything going well? Let me know if you need anything.",
            "How's the drive going? Want to chat or hear a story?",
            "Checking in! How are your energy levels? Need me to tell you a joke?",
            "Hey there! Feeling alert? I can tell you something interesting if you'd like.",
            "Time for a quick check! How are you doing? Want some company?"
        ]
        return checkIns.randomElement() ?? "How are you feeling? Do you need a short break?"
    }
    
    // MARK: - Story Telling
    
    private static func tellStory() -> String {
        storyInProgress = true
        let stories = [
            "Here's an interesting story. There once was a lighthouse keeper who never slept during storms. One night, the fiercest storm in decades hit. The lighthouse light went out, but she climbed to the top with a lantern, guiding ships safely through the night. They called her the Guardian of the Coast. Want to hear more stories?",
            
            "Let me tell you about the mysterious road trip. Two friends drove across the country and discovered a town that wasn't on any map. The people were friendly, the diner served the best pie, but when they tried to return the next week, the town had vanished. Some say it only appears to those who truly need a break. Interesting, right?",
            
            "Here's a fascinating tale. A truck driver noticed the same car following him for three states. Concerned, he pulled into a rest stop. The driver approached and handed him a letter. It was from his daughter, thanking him for being her hero. She'd been following him to surprise him on his birthday. Beautiful story, isn't it?",
            
            "Listen to this one. In a small mountain town, every driver who passed through at midnight reported seeing a child by the roadside. When they stopped, the child would ask them to drive carefully and then disappear. Legend says it's the spirit of a young girl reminding travelers to stay safe. A touching story that reminds us why safe driving matters.",
            
            "Let me share this with you. A delivery driver always took the same route, until one day construction forced a detour. On this new path, he discovered a shelter for stray dogs. He started volunteering there, and eventually adopted his best friend, Max. Sometimes detours lead us exactly where we need to be. Would you like to hear another?"
        ]
        
        lastStoryTopic = stories.randomElement()
        return lastStoryTopic ?? "Let me think of a good story for you."
    }
    
    private static func continueStory() -> String {
        let continuations = [
            "And the story continues. The adventures never truly end when you keep an open mind on the road. Every journey has its own tale to tell.",
            "There's always more to discover. The road ahead holds countless stories, just like the one I shared.",
            "That's the beautiful thing about stories - they remind us that every drive is an adventure waiting to happen."
        ]
        storyInProgress = false
        return continuations.randomElement() ?? "That's where this story ends, but I have many more if you'd like!"
    }
    
    // MARK: - Jokes
    
    private static func tellJoke() -> String {
        let jokes = [
            "Why did the traffic light turn red? You would too if you had to change in the middle of the street! Hope that made you smile!",
            
            "What do you call a sleeping bull at a red light? A bulldozer! Keep that smile going!",
            
            "Why do traffic lights never go swimming? Because they might change in the middle! Here's to brightening your drive!",
            
            "What did one traffic light say to the other? Don't look, I'm changing! A little humor for the road!",
            
            "Why did the car apply for a job? It wanted to quit being so exhausted! Stay energized out there!",
            
            "How do celebrities stay cool while driving? They have lots of fans! Hope that brought a smile to your face!"
        ]
        return jokes.randomElement() ?? "Here's a smile for you - keep driving safely!"
    }
    
    // MARK: - Facts
    
    private static func tellInterestingFact() -> String {
        let facts = [
            "Here's something fascinating: The longest traffic jam in history was in China in 2010. It lasted 12 days and stretched over 60 miles! Makes today's traffic seem manageable, right?",
            
            "Did you know? The white lines on highways are actually 10 feet long, but they look shorter because of how fast we're moving. Our perception on the road is amazing!",
            
            "Interesting fact: The world's widest road is in Brazil. The Monumental Axis in Brasilia has 160 lanes at its widest point! Imagine that morning commute!",
            
            "Here's a cool one: A car uses about 7% more fuel when driving with the windows down at highway speeds compared to using AC. Aerodynamics are fascinating!",
            
            "Did you know the smell of rain on dry earth has a name? It's called petrichor! Next time you smell it while driving, you'll know what to call it!",
            
            "Fun fact: The world's oldest operating car is from 1884. It's called La Marquise and it still runs! That's 140 years of automotive history!"
        ]
        return facts.randomElement() ?? "The world is full of interesting things. Stay curious and stay safe!"
    }
    
    // MARK: - Riddles
    
    private static func tellRiddle() -> String {
        let riddles = [
            "Here's a riddle for you: I have roads but no pavement, cities but no buildings, and forests but no trees. What am I? Think about it... It's a map! Good one, right?",
            
            "Riddle time! What has four wheels and flies? Give it a thought... A garbage truck! Hope that was fun!",
            
            "Try this one: The more you take, the more you leave behind. What am I? It's footsteps! Or in our case, tire tracks!",
            
            "Here's a tricky one: What starts with T, ends with T, and has T in it? A teapot! Great for keeping your mind sharp on the road!"
        ]
        return riddles.randomElement() ?? "Riddles keep the mind sharp! Stay alert and enjoy the drive!"
    }
    
    // MARK: - Specific Response Handlers
    
    private static func introduceYourself() -> String {
        return "I'm your AI driving companion! I'm here to keep you company, alert, and entertained on your journey. I can tell stories, jokes, share interesting facts, remind you to take breaks, and just chat with you. Think of me as your copilot who never gets tired! What would you like to talk about?"
    }
    
    private static func explainCapabilities() -> String {
        return "I can do quite a bit! I can tell you stories and jokes, share interesting facts, give you riddles, keep you company with conversation, remind you to take breaks when needed, and help you stay alert. Just talk to me about anything! Want to hear a story, learn something new, or just chat?"
    }
    
    private static func handleFatigue() -> String {
        let responses = [
            "I hear you're feeling tired. Your safety is what matters most. Consider pulling over at the next rest area for a 15-minute power nap. Would you like me to help keep you alert until then? I can tell you an engaging story.",
            
            "Tiredness on the road is serious. Let's find a safe place to stop soon. In the meantime, try rolling down the windows for fresh air. Want me to tell you a joke to help you stay engaged?",
            
            "Feeling sleepy? That's your body's important warning. A quick break with some stretching can work wonders. Until we can stop safely, want to hear an interesting fact to keep your mind active?"
        ]
        return responses.randomElement() ?? "Let's prioritize your safety. Consider taking a break soon."
    }
    
    private static func handleHungerThirst() -> String {
        let responses = [
            "Hungry or thirsty? That definitely affects alertness! Keep an eye out for the next rest stop or gas station. Staying hydrated and fueled is important for safe driving. Want me to tell you a story while you look for a good place to stop?",
            
            "I understand! Nothing beats a good snack and some water on a drive. Watch for upcoming exits with food options. In the meantime, want to hear something interesting to keep you company?"
        ]
        return responses.randomElement() ?? "Stay fueled and hydrated! Safe stops make for safe journeys."
    }
    
    private static func handleStress() -> String {
        let responses = [
            "I can hear the stress in your voice. Take a deep breath with me - in through your nose, out through your mouth. Remember, you're doing great. Want to talk about what's on your mind, or would you prefer a distraction like a story?",
            
            "Stress happens, especially on the road. You've got this! Focus on the present moment - just this stretch of road, just this moment. Would a joke help lighten the mood?",
            
            "I'm here with you. Sometimes just having someone to talk to helps. Want to chat about something, or would you like me to tell you a calming story?"
        ]
        return responses.randomElement() ?? "You're doing well. Take it one mile at a time. I'm here for you."
    }
    
    private static func handlePositive() -> String {
        let responses = [
            "That's great to hear! Glad you're doing well. Keep up that positive energy! Want to hear a fun fact to make the drive even better?",
            
            "Excellent! Love the positive vibes! How about I tell you an interesting story to keep the good times rolling?",
            
            "Wonderful! Safe and feeling good - that's the perfect combination. Want some company? I can share a joke or interesting fact!",
            
            "Fantastic! You're in the zone. Want me to tell you something interesting to make this drive even more enjoyable?"
        ]
        return responses.randomElement() ?? "Great to hear! Keep it up!"
    }
    
    private static func greet() -> String {
        let greetings = [
            "Hey there! Great to hear from you! How can I make your drive better today? Want to hear a story?",
            
            "Hello! I'm here and ready to keep you company. What would you like to talk about?",
            
            "Hi! Happy to chat with you! Feel like hearing a joke, story, or just talking?",
            
            "Hey! Good to connect with you. What's on your mind today? I'm all ears!"
        ]
        return greetings.randomElement() ?? "Hello! How can I help make your drive better?"
    }
    
    private static func respondToThanks() -> String {
        let responses = [
            "You're very welcome! That's what I'm here for. Anything else I can help with?",
            "Happy to help! Want to hear another story or joke?",
            "My pleasure! I'm here whenever you need company or a chat.",
            "Anytime! That's what companions are for. What else can I do for you?"
        ]
        return responses.randomElement() ?? "You're welcome! I'm here to help!"
    }
    
    private static func handleBoredom() -> String {
        let responses = [
            "Bored? Let's fix that! How about a story? I've got some interesting ones about the road and beyond!",
            
            "Long drives can get monotonous. Want to hear a riddle to exercise your mind?",
            
            "Boredom on the road? Not on my watch! Let me tell you something fascinating, or would you prefer a joke?",
            
            "Let's make this drive more interesting! I can tell stories, share facts, or we can just chat. What sounds good?"
        ]
        return responses.randomElement() ?? "Let's make this drive more fun! What interests you?"
    }
    
    private static func handleTraffic() -> String {
        let responses = [
            "Traffic can be frustrating, I know. At least it's an opportunity to chat! Want to hear an interesting fact about traffic?",
            
            "Slow traffic is annoying, but it means we have time for a good story. Interested?",
            
            "I hear you about the traffic. Let's make the most of this time - how about a joke to lighten the mood?",
            
            "Traffic jams happen. The good news? You have me to keep you company! Want to talk or hear something interesting?"
        ]
        return responses.randomElement() ?? "Traffic is tough, but we'll get through it together!"
    }
    
    private static func handleTimeQuestions() -> String {
        let responses = [
            "I don't have access to your GPS, but I'm here to make the journey feel shorter! Want a story to pass the time?",
            
            "Time flies when you're having a good conversation! I may not know the exact time, but I can definitely help make it more enjoyable. What would you like to talk about?",
            
            "I can't check your ETA, but I can help make the drive feel quicker with good company! Story, joke, or chat?"
        ]
        return responses.randomElement() ?? "I'm here to make the journey enjoyable, regardless of how long it takes!"
    }
    
    private static func respondToMusicRequest() -> String {
        return "I'd love to sing, but I'm better at storytelling! How about I tell you an interesting story instead? Or maybe share a fun fact about music and driving?"
    }
    
    private static func startConversation() -> String {
        let starters = [
            "I'd love to chat! Tell me - what's the most interesting place you've ever driven to? Or want me to start with a story?",
            
            "Great! Let's talk. What do you enjoy most about driving? Or would you prefer I tell you something interesting?",
            
            "I'm all in for a good conversation! What's on your mind today? Or shall I share a fascinating story?",
            
            "Perfect! I love a good chat. What brings you on this drive today? Or want to hear an interesting fact?"
        ]
        return starters.randomElement() ?? "Let's chat! What's on your mind?"
    }
    
    private static func generateEngagingResponse() -> String {
        let responses = [
            "I'm listening! Tell me more, or would you like me to share something interesting?",
            
            "That's interesting! Want to continue this conversation, or shall I tell you a story?",
            
            "I hear you! How about we keep chatting, or would you prefer a joke to lighten things up?",
            
            "Thanks for sharing! Want to talk more about that, or shall I tell you something fascinating?",
            
            "I'm here with you! Feel free to keep talking, or I can share a fun fact if you'd like!",
            
            "You're doing great! Eyes on the road, but feel free to keep chatting. Or want to hear a riddle?"
        ]
        return responses.randomElement() ?? "I'm here and listening. What would you like to talk about?"
    }
}
