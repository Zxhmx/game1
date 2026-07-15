onClipEvent(load){
   _parent.id += 1;
   id = _parent.id;
   _name = "button" + _parent.id;
   selected = false;
   target = "p1RightKey";
   var charName;
   _parent.findSym(this);
}
