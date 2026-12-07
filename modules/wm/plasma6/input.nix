{ ... }:
{
  programs.plasma.input = {
    keyboard = {
      layouts = [ { layout = "us"; } ];
      numlockOnStartup = "off";
      repeatDelay = 250;
      repeatRate = 35;
    };

    # plasma-manager requires the actual libinput identity for per-device
    # settings. Fill these IDs after the first Plasma login; see README.md.
    #
    # touchpads = [
    #   {
    #     name = "YOUR TOUCHPAD NAME";
    #     vendorId = "0000";
    #     productId = "0000";
    #
    #     enable = true;
    #     disableWhileTyping = true;
    #     pointerSpeed = 0.5;
    #     accelerationProfile = "none";
    #     naturalScroll = true;
    #     scrollMethod = "twoFingers";
    #     scrollSpeed = 0.3;
    #     rightClickMethod = "twoFingers";
    #   }
    # ];
    #
    # mice = [
    #   {
    #     name = "YOUR MOUSE NAME";
    #     vendorId = "0000";
    #     productId = "0000";
    #     acceleration = -0.25;
    #     accelerationProfile = "none";
    #   }
    # ];
  };
}
