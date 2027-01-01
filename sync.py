"""sync.py [datei ...] : überträgt alle (oder einzelne) Quelltexte in mein Studio-Fenster. Braucht mcp.py im Pfad (Umgebungsvariable DF_TOOLS)."""
import sys,os
sys.path.insert(0,os.environ["DF_TOOLS"])
from mcp import S
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+"/src/"
W={"client":"game.StarterPlayer.StarterPlayerScripts.Client","shared":"game.ReplicatedStorage.Shared","server":"game.ServerScriptService.Server","first":"game.ReplicatedFirst"}
fs=sys.argv[1:] or [d+"/"+f for d in W for f in sorted(os.listdir(R+d)) if f.endswith(".luau")]
s=S()
for f in fs:
    d,n=f.split("/");n=n[:-5];c="ModuleScript"
    if n.endswith(".server"):n,c=n[:-7],"Script"
    if n.endswith(".client"):n,c=n[:-7],"LocalScript"
    e="="*5
    r=s.call("execute_luau",datamodel_type="Edit",code=f'local p={W[d]} local x=p:FindFirstChild("{n}") if not x then x=Instance.new("{c}") x.Name="{n}" x.Parent=p end x.Source=[{e}[\n{open(R+f).read()}]{e}] return #x.Source')
    print(f,r[:120])
s.close()
