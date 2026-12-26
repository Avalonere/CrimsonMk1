"""build.py: packs CrimsonMk1 into release/CrimsonMk1-<version>.zip (version is read from README.txt); refreshes defaults.lua, the copy of config.lua that supplies settings a user's own config.lua lacks"""
import zipfile,re,os,shutil
d=os.path.dirname(os.path.abspath(__file__)); t=open(d+'/README.txt',encoding='utf8').read(); v=re.search(r'Version ([\d.]+\d)',t)[1]; o=f'{d}/release/CrimsonMk1-{v}.zip'
shutil.copyfile(d+'/CrimsonMk1/Scripts/config.lua',d+'/CrimsonMk1/Scripts/defaults.lua')
with zipfile.ZipFile(o,'w',zipfile.ZIP_DEFLATED) as z:
    for f in('main.lua','overdrive.lua','config.lua','defaults.lua'): z.write(f'{d}/CrimsonMk1/Scripts/{f}',f'CrimsonMk1/Scripts/{f}')
    z.writestr('CrimsonMk1/enabled.txt',''); z.write(d+'/README.txt','CrimsonMk1/README.txt'); z.write(d+'/README_CN.txt','CrimsonMk1/README_CN.txt')
    print(o,z.namelist())
