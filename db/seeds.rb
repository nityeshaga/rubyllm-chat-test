# Seed some models so the UI has options to display
# (In production you'd run `rails ruby_llm:load_models` to fetch from APIs)

puts "Seeding models..."

models_data = [
  {
    model_id: "claude-haiku-4-5-20251001",
    name: "Claude Haiku 4.5",
    provider: "anthropic",
    family: "claude",
    context_window: 200_000,
    max_output_tokens: 8_192,
    capabilities: ["chat", "function_calling"],
    modalities: { input: ["text", "image"], output: ["text"] },
    pricing: { text_tokens: { standard: { input_per_million: 1.0, output_per_million: 5.0 } } }
  },
  {
    model_id: "claude-sonnet-4-6-20260319",
    name: "Claude Sonnet 4.6",
    provider: "anthropic",
    family: "claude",
    context_window: 200_000,
    max_output_tokens: 16_384,
    capabilities: ["chat", "function_calling"],
    modalities: { input: ["text", "image"], output: ["text"] },
    pricing: { text_tokens: { standard: { input_per_million: 3.0, output_per_million: 15.0 } } }
  },
  {
    model_id: "gpt-5-nano",
    name: "GPT-5 Nano",
    provider: "openai",
    family: "gpt-5",
    context_window: 128_000,
    max_output_tokens: 16_384,
    capabilities: ["chat", "function_calling"],
    modalities: { input: ["text", "image"], output: ["text"] },
    pricing: { text_tokens: { standard: { input_per_million: 0.5, output_per_million: 2.0 } } }
  },
  {
    model_id: "gpt-5-mini",
    name: "GPT-5 Mini",
    provider: "openai",
    family: "gpt-5",
    context_window: 128_000,
    max_output_tokens: 16_384,
    capabilities: ["chat", "function_calling"],
    modalities: { input: ["text", "image"], output: ["text"] },
    pricing: { text_tokens: { standard: { input_per_million: 1.5, output_per_million: 6.0 } } }
  }
]

models_data.each do |data|
  Model.find_or_create_by!(provider: data[:provider], model_id: data[:model_id]) do |m|
    m.name = data[:name]
    m.family = data[:family]
    m.context_window = data[:context_window]
    m.max_output_tokens = data[:max_output_tokens]
    m.capabilities = data[:capabilities]
    m.modalities = data[:modalities]
    m.pricing = data[:pricing]
  end
end

puts "Seeded #{Model.count} models."

# Seed sample chats with messages so you can see the UI immediately
puts "Seeding sample chats..."

haiku = Model.find_by(model_id: "claude-haiku-4-5-20251001")

# Chat 1: A coding question
chat1 = Chat.create!(model: haiku, created_at: 2.hours.ago)
Message.create!(chat: chat1, role: "user", content: "How do I set up a has_many :through association in Rails?", created_at: 2.hours.ago, input_tokens: 18, output_tokens: 0)
Message.create!(chat: chat1, role: "assistant", content: <<~MD.strip, created_at: 2.hours.ago + 5.seconds, input_tokens: 0, output_tokens: 245)
  A `has_many :through` association lets you connect two models via a join model. Here's a classic example:

  ```ruby
  # app/models/doctor.rb
  class Doctor < ApplicationRecord
    has_many :appointments
    has_many :patients, through: :appointments
  end

  # app/models/appointment.rb
  class Appointment < ApplicationRecord
    belongs_to :doctor
    belongs_to :patient
  end

  # app/models/patient.rb
  class Patient < ApplicationRecord
    has_many :appointments
    has_many :doctors, through: :appointments
  end
  ```

  You'll need a migration for the join table:

  ```bash
  rails generate model Appointment doctor:references patient:references
  rails db:migrate
  ```

  Then you can do things like:
  ```ruby
  doctor.patients          # all patients for a doctor
  patient.doctors          # all doctors for a patient
  doctor.appointments      # the join records
  ```

  The join model (`Appointment`) can also hold extra data like `scheduled_at`, `notes`, etc. That's the main advantage over `has_and_belongs_to_many`.
MD

Message.create!(chat: chat1, role: "user", content: "Can I add validations to the join model?", created_at: 1.hour.ago + 50.minutes, input_tokens: 12, output_tokens: 0)
Message.create!(chat: chat1, role: "assistant", content: <<~MD.strip, created_at: 1.hour.ago + 50.minutes + 3.seconds, input_tokens: 0, output_tokens: 120)
  Absolutely! That's one of the best things about `has_many :through`. Since the join model is a full ActiveRecord model, you can add any validations:

  ```ruby
  class Appointment < ApplicationRecord
    belongs_to :doctor
    belongs_to :patient

    validates :scheduled_at, presence: true
    validates :doctor_id, uniqueness: { scope: :patient_id, message: "already has an appointment with this patient" }

    scope :upcoming, -> { where("scheduled_at > ?", Time.current) }
  end
  ```

  You can also add callbacks, scopes, and methods. It's just a regular model.
MD

# Chat 2: A general knowledge conversation
chat2 = Chat.create!(model: haiku, created_at: 1.hour.ago)
Message.create!(chat: chat2, role: "user", content: "What's the difference between a mutex and a semaphore?", created_at: 1.hour.ago, input_tokens: 14, output_tokens: 0)
Message.create!(chat: chat2, role: "assistant", content: <<~MD.strip, created_at: 1.hour.ago + 4.seconds, input_tokens: 0, output_tokens: 180)
  Both are synchronization primitives, but they serve different purposes:

  **Mutex (Mutual Exclusion)**
  - Binary lock: either locked or unlocked
  - Only the thread that locked it can unlock it (ownership)
  - Used to protect a critical section so only one thread accesses it at a time
  - Think: "only one person can use the bathroom key"

  **Semaphore**
  - Counter-based: can allow N threads to access a resource simultaneously
  - No ownership concept: any thread can signal (increment) the semaphore
  - Used to limit concurrent access to a pool of resources
  - Think: "parking lot with N spaces"

  **Quick comparison:**
  | | Mutex | Semaphore |
  |---|---|---|
  | Count | 1 (binary) | N (configurable) |
  | Ownership | Yes | No |
  | Use case | Exclusive access | Resource pooling |

  A binary semaphore (count=1) looks similar to a mutex but lacks ownership semantics, which means any thread can release it - a subtle but important distinction for debugging deadlocks.
MD

# Chat 3: Short creative chat
chat3 = Chat.create!(model: haiku, created_at: 30.minutes.ago)
Message.create!(chat: chat3, role: "user", content: "Write a haiku about debugging", created_at: 30.minutes.ago, input_tokens: 8, output_tokens: 0)
Message.create!(chat: chat3, role: "assistant", content: <<~MD.strip, created_at: 30.minutes.ago + 2.seconds, input_tokens: 0, output_tokens: 25)
  Print statements glow
  Through tangled logic and loops
  The bug hides in plain sight
MD

puts "Seeded #{Chat.count} chats with #{Message.count} messages."
puts "Done! Visit http://localhost:3000 to see the chat UI."
