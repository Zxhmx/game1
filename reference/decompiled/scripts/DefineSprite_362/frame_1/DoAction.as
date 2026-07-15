onEnterFrame = function()
{
   if(_parent._parent.objAttached == false)
   {
      play();
   }
   else
   {
      gotoAndStop(15);
   }
};
