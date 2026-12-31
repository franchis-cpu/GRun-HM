using Toybox.Application;
using Toybox.Graphics;
import Toybox.Lang;


class GRunApp extends Application.AppBase
{
  protected var gRunView = null;
  
  function initialize()
  {
    //System.println("Garmin Fr165 (High Memory)");
    AppBase.initialize();
  }
  
  
  public static function getTextDimensions(dc, value, font) as [Number, Number]
  {
    var textDimensions = dc.getTextDimensions(value, font) as [Number, Number];
    
    var yFactor = 1.65;
    if (font > 5) { 
      textDimensions[0] *= 0.98;
      yFactor = 1.7;
    }

    if (font < 2) { yFactor = 1.4; }
    textDimensions[1] = textDimensions[1] - (yFactor * dc.getFontDescent(font)).toNumber() + 2;
    
    return textDimensions;
  }
    

  public static function getYOffset(font)
  {
    var yOffset = 0;
    if (font >= 7) { yOffset = 1; }
    else if (font == 0) { yOffset = 0; }    
    else if (font <= 3) { yOffset = -1; }
    
    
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