using Toybox.Application;
using Toybox.Graphics;
import Toybox.Lang;


class GRunApp extends Application.AppBase
{
  protected var gRunView = null;
  
  function initialize()
  {
    //System.println("Garmin Venu4 (High Memory)");
    AppBase.initialize();
  }
  
  
  public static function getTextDimensions(dc, value, font) as [Number, Number]
  {
    var textDimensions = dc.getTextDimensions(value, font) as [Number, Number];
    
    if (font >= 7)
    {
        textDimensions[0] -= 5;
        textDimensions[1] = textDimensions[1] - (0.1 * dc.getFontDescent(font)).toNumber();
    }
    
    else if (font <= 1) { textDimensions[0] += 2; }
    textDimensions[1] = textDimensions[1] - (1.6 * dc.getFontDescent(font)).toNumber();
    
    return textDimensions;
  }
  
  
  public static function getYOffset(font)
  {
    var yOffset = 0;
    if (font >= 7) { yOffset = 2; }
    else if (font >= 5) { yOffset = 1; }
    else if (font == 4) { yOffset = -1; }
    
    else if (font == 2) { yOffset = -1; }
    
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