using Toybox.Application;
using Toybox.WatchUi;
import Toybox.Lang;


class GRunSettingsMenu extends WatchUi.Menu2
{
  function initialize()
  {
    Menu2.initialize({ :title => "GRun Settings" });

    var enabled = Application.Properties.getValue("AntPowerEnabled");
    if (!(enabled instanceof Boolean))
    {
      enabled = false;
    }

    addItem(new WatchUi.ToggleMenuItem(
      "ANT+ Power",
      { :enabled => "ANT+ Sensor", :disabled => "Native Power" },
      :antPowerEnabled,
      enabled,
      null
    ));
  }
}


class GRunSettingsDelegate extends WatchUi.Menu2InputDelegate
{
  private var gRunView;

  function initialize(view)
  {
    Menu2InputDelegate.initialize();
    gRunView = view;
  }

  function onSelect(item as WatchUi.MenuItem) as Void
  {
    if (item.getId() == :antPowerEnabled && item instanceof WatchUi.ToggleMenuItem)
    {
      var enabled = item.isEnabled();
      Application.Properties.setValue("AntPowerEnabled", enabled);
      if (gRunView != null)
      {
        gRunView.initializeUserData();
      }
      WatchUi.requestUpdate();
    }
  }

  function onBack() as Void
  {
    WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
  }
}
