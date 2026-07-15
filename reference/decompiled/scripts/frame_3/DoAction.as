if(safeMode != true)
{
   gotoAndStop("checker");
}
onEnterFrame = function()
{
   var _loc1_;
   if(getBytesTotal() == getBytesLoaded() and _currentframe < 101)
   {
      gotoAndPlay(103);
   }
   else
   {
      _loc1_ = Math.round(getBytesLoaded() / getBytesTotal() / 100);
      gotoAndStop(2, _loc1_);
   }
};
