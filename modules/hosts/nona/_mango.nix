{ primaryMonitor, ... }:

{
  wayland.windowManager.mango.settings = {
    monitor_rule = [
      # Internal
      "name:^${primaryMonitor}$,width:2560,height:1600,refresh:240,x:0,y:0,scale:1,vrr:1,hdr:1,hdr_max_lum:617,hdr_max_avg_lum:400"
      # Home
      "name:^HDMI-A-1$,width:3840,height:2160,refresh:120,x:2560,y:-560,scale:1,vrr:1,hdr:1,primary:1"
      "name:^DP-2$,width:2560,height:1080,refresh:60,x:6400,y:-760,scale:1,rr:1"
      # Work
      "name:^DP-7$,width:2560,height:1440,refresh:74.97,x:-1280,y:-1440,scale:1"
      "name:^DP-6$,width:2560,height:1440,refresh:74.97,x:1280,y:-1440,scale:1"
    ];
  };

  wayland.windowManager.mango.extraConfig = ''
    bind=SUPER,backslash,spawn_shell,systemctl is-active --quiet keyd && systemctl stop keyd || systemctl start keyd
  '';
}
