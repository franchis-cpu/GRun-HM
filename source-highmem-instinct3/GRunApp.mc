using Toybox.Application;
using Toybox.Graphics;
import Toybox.Lang;


class GRunApp extends Application.AppBase
{
  protected var gRunView = null;
  
  function initialize()
  {
    //System.println("Garmin Instinct 3 (High Memory)");
    AppBase.initialize();
  }
    
  
  public static function getTextDimensions(dc, value, font) as [Number, Number]
  {
    var textDimensions = dc.getTextDimensions(value, font) as [Number, Number];
    
    if (font > 4) { 
      textDimensions[1] = textDimensions[1] - (2.1 * dc.getFontDescent(font)).toNumber();
    } else {
      textDimensions[1] = textDimensions[1] - (1.5 * dc.getFontDescent(font)).toNumber();
    }

    return textDimensions;
  }
  
  
  public static function getYOffset(font)
  {
    var yOffset = -7;

    if (font == 6) { yOffset = -6; }
    else if (font == 5) { yOffset = -6; }
    else if (font == 4) { yOffset = -3; }
    else if (font < 4) { yOffset = -2; }
    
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