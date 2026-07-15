onClipEvent(enterFrame){
   peopleD.text = _root.peopleCollected + "/" + _root.people;
   heliStats.text = Math.round(_root.heli.life);
}
