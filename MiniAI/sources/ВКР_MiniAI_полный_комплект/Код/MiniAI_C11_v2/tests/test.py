#!/usr/bin/env python3
"""Regression tests focused on safety: never mutate state on malformed input."""
import subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
EXE=ROOT/'mini_ai'
count=0

def run(*args,stdin=None):
    p=subprocess.run([str(EXE),*args],input=stdin,text=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=5)
    assert p.returncode==0,(p.returncode,p.stderr)
    return p.stdout

def test(label, commands, required, forbidden=()):
    global count
    res=run(*commands)
    for text in required:
        assert text in res,(label,'missing',text,res)
    for text in forbidden:
        assert text not in res,(label,'unexpected',text,res)
    count+=1

valid=[
 ('timer minute',['поставь таймер на 10 минут'],['600 секунд']),
 ('timer hour minute',['таймер на 1 час 30 минут'],['5400 секунд']),
 ('timer 60 seconds',['таймер на 60 секунд'],['60 секунд']),
 ('timer 2 hours',['поставь таймер на 2 часа'],['7200 секунд']),
 ('timer max',['таймер на 24 часа'],['86400 секунд']),
 ('brightness absolute',['яркость 60'],['Яркость: 60%']),
 ('brightness zero',['яркость 0'],['Яркость: 0%']),
 ('brightness 100',['яркость 100'],['Яркость: 100%']),
 ('brightness increase',['увеличь яркость'],['Яркость: 60%']),
 ('brightness decrease',['уменьши яркость'],['Яркость: 40%']),
 ('brightness delta',['увеличь яркость на 20'],['Яркость: 70%']),
 ('brightness zero delta',['увеличь яркость на 0'],['Яркость: 50%']),
 ('brightness target',['увеличь яркость до 80'],['Яркость: 80%']),
 ('brightness reduce target',['уменьши яркость до 20'],['Яркость: 20%']),
 ('volume 40',['громкость 40'],['Громкость: 40%']),
 ('volume plus',['увеличь громкость на 5'],['Громкость: 55%']),
 ('volume minus',['уменьши громкость на 5'],['Громкость: 45%']),
 ('volume louder',['громче'],['Громкость: 60%']),
 ('volume quieter',['тише'],['Громкость: 40%']),
 ('wifi off',['выключи wifi'],['Wi-Fi: выключено']),
 ('wifi on',['включи wifi'],['Wi-Fi: включено']),
 ('wifi hyphen',['выключи wi-fi'],['Wi-Fi: выключено']),
 ('bt on',['включи bluetooth'],['Bluetooth: включено']),
 ('bt off',['выключи bluetooth'],['Bluetooth: выключено']),
 ('dark on',['включи темную тему'],['Темная тема: включено']),
 ('dark off',['выключи темную тему'],['Темная тема: выключено']),
 ('help',['помощь'],['Офлайн-демо']),
 ('hello',['привет'],['Привет']),
 ('time',['время'],['Местное время']),
 ('llnr',['что такое LNNR'],['LNNR']),
 ('status',['какие настройки'],['яркость=50%']),
 ('cancel',['отмени таймер'],['Таймер отменен']),
 ('timer query',['сколько осталось таймера'],['Активного таймера нет']),
]
for label,cmd,expected in valid:test(label,cmd,expected)

invalid=[
 'не отменяй таймер','не включай wifi','не выключай bluetooth','не увеличивай яркость',
 'не ставь таймер на 10 минут','не снижай громкость','никогда не включай wifi',
 'таймер на -5 минут','яркость -10','громкость -20','яркость +10',
 'таймер на 0 минут','таймер на 25 часов','таймер на 1 час 30','таймер на 2 минуты 5',
 'таймер на 3 попугая','таймер на пять минут','таймер на 10 минут 20 секунд 30 минут 40 секунд',
 'таймер на 1 час и 30 минут','таймер на 999999999999999999999 минут',
 'яркость 101','громкость 101','увеличь яркость на -5','увеличь яркость до 101',
 'увеличь яркость на 150','увеличь яркость на 10 до 20',
 'выключи wifi и включи bluetooth','включи wifi потом выключи bluetooth',
 'включи wifi; выключи bluetooth','включи wifi, выключи bluetooth',
 'что означает выключи wifi','как выключить wifi','почему отключать wifi',
 'включи wifi?','как поставить таймер на 5 минут','зачем повышать яркость',
 'расскажи как включить bluetooth','установи яркость и громкость 20',
 'выключи wifi яркость 60','включи wifi выключи wifi',
 'увеличь яркость уменьши яркость','таймер на 5 минут отменить таймер',
 'бла бла включи wifi','случайный текст яркость 60',
 'выключи wifi пожалуйста потом','включи wifi не','сделай wifi выключи',
 'таймер на 4 минуты пожалуйста и выключи wifi',
 'включи wi-fi! и поставь таймер на 5 минут',
]
for text in invalid:
    test('reject '+text,[text,'какие настройки'],['яркость=50%','Wi-Fi=вкл','Bluetooth=выкл'])

# Stateful invariants must be tested in the SAME process.
test('preserve active timer on negation',[
 'таймер на 10 минут','не отменяй таймер','сколько осталось таймера'],['600 секунд','До конца таймера'])
test('preserve timer on negative duration',[
 'таймер на 10 минут','таймер на -5 минут','сколько осталось таймера'],['600 секунд','До конца таймера'])
test('preserve state on question',[
 'выключи wifi','что означает включи wifi','какие настройки'],['Wi-Fi=выкл'])
test('preserve brightness on zero relative',[
 'яркость 45','увеличь яркость на 0','какие настройки'],['яркость=45%'])
test('reject compound atomically',[
 'выключи wifi и включи bluetooth','какие настройки'],['Wi-Fi=вкл','Bluetooth=выкл'])
test('set brightness target',[
 'яркость 40','увеличь яркость до 80','какие настройки'],['яркость=80%'])
test('unknown must not mutate',[
 'яркость 60','сделай это быстрее','какие настройки'],['яркость=60%'])

# Very long lines must be consumed, never split into executable commands.
longline='не '+'т'*2200+' выключи wifi\n'
out=run(stdin='яркость 45\n'+longline+'какие настройки\nвыход\n')
assert 'полностью отброшена' in out and 'яркость=45%' in out and 'Wi-Fi=вкл' in out,out
count+=1
# Compound rejected even if it starts with a valid operation.
out=run(stdin='яркость 45\nвключи wifi; яркость 100\nкакие настройки\nвыход\n')
assert 'яркость=45%' in out and 'Wi-Fi=вкл' in out,out
count+=1
print(f'PASS: {count} functional and regression cases')
