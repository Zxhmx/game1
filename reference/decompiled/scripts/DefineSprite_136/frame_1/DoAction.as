onLoad = function()
{
   if(_name == "two" || _parent._name == "two")
   {
      gotoAndStop(_root.p2dress);
   }
   else if(_name == "one" || _parent._name == "one")
   {
      gotoAndStop(_root.p1dress);
   }
};
onEnterFrame = function()
{
   if(_name == "two" || _parent._name == "two")
   {
      gotoAndStop(_root.p2dress);
   }
   else if(_name == "one" || _parent._name == "one")
   {
      gotoAndStop(_root.p1dress);
   }
};
stop();
