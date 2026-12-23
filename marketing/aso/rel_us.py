# Relevance for US phrases with popularity >= 15. 5 = exactly Kinwii, 4 = core use, 3 = adjacent, 2 = weak, 1 = wrong intent, B = brand (1, never in listing)
R = {}
def s(rel, txt):
    for k in txt.strip().split("\n"): R[k.strip()] = rel
s(5, """goal planner
goal setting
goal tracker
goals tracker
goals
goal
life goals
weekly goals
planner and journal
journal planner
diary planner
reflection
reflection app
self reflection
reflect
daily review
weekly planner
week planner
ai coach
ai life coach
personal coach
ai journal
ai planner
smart goals
achievement tracker
progress tracker
growth tracker
milestone tracker
resolution tracker
12 week year
okr
lessons
daily questions
daily check in
check in app
planner notebook
notebook planner""")
s(4, """planner
journal
diary
daily planner
daily journal
journal prompts
guided journal
writing prompts
private journal
diary with lock
diary with password
secret diary
dear diary
private notes
simple journal
simple planner
journal app
diary app
mindset
discipline
self discipline
accountability
accountability app
accountability partner
self improvement
self growth
personal growth
growth
improve
kaizen
life planner
life organizer
life tracker
day planner
day organizer
daily log
lifelog
work log
work journal
business journal
study log
practice log
practice tracker
thought journal
thoughts
brain dump
priorities
focus
stay focused
deep work
deep focus
focus mode
one thing
done list
daily progress
dream board
vision
vision board
north star
intentions
purpose
values
meaning
life reset
reset
rebuild
fresh start
new year
new me
level up
level up life
best self
mentor
life coach
2027 planner
planner 2027
yearly planner
productivity planner
planning
planning app
plan
weekly schedule
weekly to do list
to do planner
daily organizer
daily tasks
daily to do
smart planner
on device ai
offline ai
private ai
ai productivity
consistency
consistency tracker
monk mode
lock in
ambition
step by step
compound
patience
night routine
morning pages
daily habits
mental clarity
overthinking
entrepreneur
startup
ceo
build a business
business planner
writing journal
writing tracker
stoic journal
stoic
stoicism
stoic quotes
seneca
marcus aurelius
5 minute journal""")
s(3, """productivity
productivity app
productivity tracker
motivation
motivation app
daily motivation
motivational
hustle
grind
grit
hard work
transformation
self help
self love
confidence
self esteem
time management
time blocking
timebox
eisenhower matrix
gtd
getting things done
procrastination
executive function
adhd planner
adhd focus
adhd to do
burnout
stress
to do list
todo
tasks
task manager
task planner
task list
task tracker
task organizer
daily checklist
checklist app
organizer
work planner
project planner
project tracker
side hustle
small business
freelancer
freelance
maker
creator
content planner
content creator planner
business ideas
ideas
study planner
study tracker
student planner
college planner
school planner
homework planner
academic planner
phd
novel planner
word count tracker
fitness planner
fitness journal
workout journal
fitness goals tracker
piano practice
guitar practice
drawing practice
coding practice
learn to code
habit journal
habit stacking
atomic habits
dopamine
dopamine detox
mindfulness
balance
simple life
daily routine
morning routine
routine
routine planner
routine tracker
hourly planner
day tracker
digital planner
bullet journal
bujo
monthly planner
calendar planner
daily schedule planner
schedule
agenda planner
aesthetic planner
aesthetic journal
cute planner
ipad planner
planner app
planner widget
free planner
journal free
journaling
daily notes
mood journal
mental health journal
anxiety journal
gratitude journal
gratitude
manifestation journal
manifestation
manifest
prayer journal
bible journal
affirmations
quotes
daily quotes
motivational quotes
glow up
energy tracker
wellness tracker
trends
today i learned
til
review
retro
mom planner
zen planner
concentration""")
s(2, """notes
note taking
quick notes
notes app
habit tracker
habit tracker app
habit app
habits
mood tracker
self care
self care app
reminders
reminder app
widget
home screen widget
focus timer
pomodoro
focus app
focus tracker
health tracker
fitness tracker
gym tracker
workout planner
reading tracker
marathon
ai therapist
calm
better me
75 hard
dreams
minimalist to do list""")
s(1, """goodnotes
notion
finch
todoist
structured
google tasks
ticktick
things 3
streaks
habitica
microsoft to do
fabulous
day one
daylio
any do
sunsama
penzu
diarium
akiflow
me plus
reflectly
rosebud journal
grid diary
presently
daily stoic""")
BRANDS = set("""goodnotes notion finch todoist structured google tasks ticktick things 3 streaks habitica microsoft to do fabulous day one daylio any do sunsama penzu diarium akiflow me plus reflectly rosebud journal grid diary presently daily stoic calm better me 75 hard stoic 5 minute journal""".split("  "))
BRAND_LIST = ["goodnotes","notion","finch","todoist","structured","google tasks","ticktick","things 3","streaks","habitica","microsoft to do","fabulous","day one","daylio","any do","sunsama","penzu","diarium","akiflow","me plus","reflectly","rosebud journal","grid diary","presently","daily stoic","calm","better me","75 hard","stoic","5 minute journal"]
# second pass: generic single words whose searchers mostly want something else
for k,v in {"ceo":2,"reset":3,"rebuild":2,"thoughts":3,"compound":2,"lock in":3,"mentor":3,"new year":3,"improve":3,"ambition":3,
            "purpose":3,"north star":3,"private notes":3,"offline ai":3,"on device ai":3,"private ai":3,"work log":3,"lifelog":3,"brain dump":3,
            "level up":3,"level up life":3,"vision":3,"growth":3,"fresh start":3,"patience":3,"values":3,"meaning":3,"focus":4,
            "personal planner":4,"night routine":3,"stoic quotes":3,"seneca":2,"marcus aurelius":2,"mental clarity":3,"overthinking":3,
            "step by step":2,"one thing":3,"done list":3,"study log":3,"practice log":3,"practice tracker":3,"business journal":3,"build a business":3,
            "dream board":3,"ai productivity":3,"monk mode":3,"consistency":3}.items(): R[k]=v
R["best self"]=1; BRAND_LIST.append("best self")
