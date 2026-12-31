using Toybox.Application;
using Toybox.Graphics;
import Toybox.Lang;


class GRunApp extends Application.AppBase
{
  protected var gRunView = null;
  
  function initialize()
  {
    //System.println("Garmin Fenix 8 (High Memory)");
    AppBase.initialize();
  }
  
  
  public static function getTextDimensions(dc, value, font) as [Number, Number]
  {
    var textDimensions = dc.getTextDimensions(value, font) as [Number, Number];
    
    var yFactor = 1.7;
    if (font < 5) { yFactor = 1.5; }
    textDimensions[1] = textDimensions[1] - (yFactor * dc.getFontDescent(font)).toNumber();
    
    return textDimensions;
  }
  
  
  public static function getYOffset(font)
  {
    var yOffset = 0;
    if (font >= 8) { yOffset = 4; }
    else if (font >= 5) { yOffset = 2; }
    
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