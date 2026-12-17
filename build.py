import os
from xml.sax.saxutils import escape
B=os.path.dirname(os.path.abspath(__file__))
n=[0]
def item(cls,name,file,kids=''):
    n[0]+=1
    src=open(os.path.join(B,'src/DahrlAdmin',file),encoding='utf-8').read()
    assert ']]>' not in src
    return f'<Item class="{cls}" referent="R{n[0]}"><Properties><string name="Name">{escape(name)}</string><ProtectedString name="Source"><![CDATA[{src}]]></ProtectedString></Properties>{kids}</Item>'
kids=''.join(item('ModuleScript',x,x+'.lua') for x in ('Config','Commands','Security'))+item('LocalScript','Client','Client.client.lua')
open(os.path.join(B,'DahrlAdmin.rbxmx'),'w',encoding='utf-8').write('<roblox version="4">'+item('Script','DahrlAdmin','init.server.lua',kids)+'</roblox>')
