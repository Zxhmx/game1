function unselect()
{
   this["button" + lastSelectedButton].selected = false;
   selectedButton = 0;
}
function findSym(target)
{
   if(_root[target.target] >= 37 and _root[target.target] <= 40 || _root[target.target] >= 188 and _root[target.target] <= 191)
   {
      if(_root[target.target] == 37)
      {
         target.keyName.text = "LEFT";
      }
      if(_root[target.target] == 38)
      {
         target.keyName.text = "UP";
      }
      if(_root[target.target] == 39)
      {
         target.keyName.text = "RIGHT";
      }
      if(_root[target.target] == 40)
      {
         target.keyName.text = "DOWN";
      }
      if(_root[target.target] == 188)
      {
         target.keyName.text = ",";
      }
      if(_root[target.target] == 190)
      {
         target.keyName.text = ".";
      }
      if(_root[target.target] == 191)
      {
         target.keyName.text = "/";
      }
   }
   else
   {
      target.keyName.text = chr(_root[target.target]);
   }
}
stop();
id = 0;
selectedButton = 0;
onEnterFrame = function()
{
   target = this["button" + selectedButton].target;
   this["button" + selectedButton].selected = true;
   if(lastSelectedButton != selectedButton)
   {
      this["button" + lastSelectedButton].selected = false;
      lastSelectedButton = selectedButton;
   }
};
var keyListener = new Object();
keyListener.onKeyDown = function()
{
   var _loc2_ = Key.getCode();
   var _loc3_ = chr(Key.getAscii());
   shower = _loc2_ + "   " + _loc3_;
   if(_loc2_ != 27)
   {
      _root[target] = _loc2_;
      keySpace.keyDisplay = _loc3_;
   }
};
Key.addListener(keyListener);
currentKey = false;
keySpace = false;
