using Toybox.Application;
using Toybox.Graphics;
import Toybox.Lang;


class GRunApp extends Application.AppBase
{
  protected var gRunView = null;
  
  function initialize()
  {
    //System.println("Garmin (High Memory)");
    AppBase.initialize();
  }
    
  
  public static function getTextDimensions(dc, value, font) as [Number, Number]
  {
    var textDimensions = dc.getTextDimensions(value, font) as [Number, Number];
    
    // D2 Charlie
    // D2 Delta
    // D2 Delta PX
    // D2 Delta S
    // Descent Mk1
    // Fenix 5 Plus
    // Fenix 5S Plus
    // Fenix 5X
    // Fenix 5X Plus
    var yPixel = 5;
    if (font < 7)
    {
      textDimensions[0] += 2;
      
      if (font < 5) { yPixel = 4; }
      else { yPixel = 3; }
    }
    
    textDimensions[1] = textDimensions[1] - (2 * dc.getFontDescent(font)) + yPixel;
    return textDimensions;
  }
  
  
  public static function getYOffset(font)
  {
    // D2 Charlie
    // D2 Delta
    // D2 Delta PX
    // D2 Delta S
    // Descent Mk1
    // Fenix 5 Plus
    // Fenix 5S Plus
    // Fenix 5X
    // Fenix 5X Plus
    var yOffset = -1;
    if (font == 2) { yOffset = -2; }
    
    return yOffset;
  }

  
  function onSettingsChanged()
  {
    AppBase.onSettingsChanged();
    if (gRunView != null) { gRunView.initializeUserData(); }
  }
  

  function getInitialView()
  {
    if (gRunView == null) { gRunView = new GRunViewHighMem(); }
    return [ gRunView ];
  }

  function getSettingsView()
  {
    return GRunViewHighMem.createSettingsView(gRunView);
  }

  function onStop(state)
  {
    if (gRunView != null) { gRunView.releaseAntPowerSensor(); }
    AppBase.onStop(state);
  }
}