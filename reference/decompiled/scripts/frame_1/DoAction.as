stop();
MENUchanged = new ContextMenu();
MENUchanged.hideBuiltInItems();
_root.menu = MENUchanged;
protocol = _url.substr(0,_url.indexOf(":"));
if(protocol == "file")
{
   safeMode = true;
   play();
}
