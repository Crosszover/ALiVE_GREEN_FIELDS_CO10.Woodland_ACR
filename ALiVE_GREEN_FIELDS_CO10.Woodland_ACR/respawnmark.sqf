[] spawn {
while {true} do {
_dir = random 360;
_range = (random 80) + 20;
"respawn_east" setmarkerPos [(getpos SL2 select 0) + (sin _dir) * _range, (getpos SL2 select 1) + (cos _dir) * _range, 0];
sleep 60;
};
};