using Toybox.Ant;
using Toybox.System;
import Toybox.Lang;


// Connects directly to an ANT+ Power profile sensor (device type 11)
// and decodes Data Page 0x10 power readings.
class AntPowerSensor
{
  // ANT+ Power profile constants
  private const DEVICE_TYPE = 11;              // 0x0B: ANT+ Power
  private const PERIOD = 8182;                 // ~4.005 Hz (32768 / 8182)
  private const RADIO_FREQUENCY = 57;          // 2457 MHz (ANT+ RF channel)
  private const PAGE_STANDARD_POWER = 0x10;    // Data Page 16: Standard Power-Only
  private const INVALID_POWER = 0xFFFF;
  private const COAST_TIMEOUT_MS = 3000;       // Zero power if event count stalls
  private const STALE_TIMEOUT_MS = 5000;       // Mark disconnected if packets stop

  private var channel as Ant.GenericChannel or Null = null;
  private var isClosed as Boolean = false;
  private var configuredDeviceId as Number = 0;
  private var lockedDeviceNumber as Number = 0;

  private var currentPower as Number or Null = null;
  private var lastEventCount as Number = -1;
  private var lastPacketTime as Number = 0;
  private var lastEventChangeTime as Number = 0;


  function initialize(antDeviceId as Number)
  {
    openChannel(antDeviceId);
  }


  private function buildDeviceConfig(antDeviceId as Number) as Ant.DeviceConfig
  {
    var deviceNumber = 0;
    var transmissionType = 0;

    if (antDeviceId > 0)
    {
      if (antDeviceId <= 0xFFFF)
      {
        deviceNumber = antDeviceId;
        transmissionType = 0; // Wildcard transmission type for standard 16-bit IDs
      }
      else
      {
        // Extended 20-bit ANT+ ID: lower 16 bits in deviceNumber,
        // upper 4 bits in transmissionType upper nibble with Bike Power lower nibble (0x05)
        deviceNumber = antDeviceId & 0xFFFF;
        transmissionType = (((antDeviceId >> 16) & 0x0F) << 4) | 0x05;
      }
    }

    return new Ant.DeviceConfig({
      :deviceNumber => deviceNumber,
      :deviceType => DEVICE_TYPE,
      :transmissionType => transmissionType,
      :messagePeriod => PERIOD,
      :radioFrequency => RADIO_FREQUENCY,
      :searchTimeoutLowPriority => 10, // 25 seconds (10 * 2.5s)
      :searchThreshold => 0
    });
  }


  private function openChannel(antDeviceId as Number) as Void
  {
    if (!(Toybox has :Ant)) { return; }

    configuredDeviceId = antDeviceId;
    lockedDeviceNumber = 0;

    try
    {
      var chanAssign = new Ant.ChannelAssignment(
        Ant.CHANNEL_TYPE_RX_NOT_TX,
        Ant.NETWORK_PLUS
      );

      var ch = new Ant.GenericChannel(method(:onMessage), chanAssign);
      ch.setDeviceConfig(buildDeviceConfig(antDeviceId));
      ch.open();
      channel = ch;
      isClosed = false;
    }
    catch (e)
    {
      release();
    }
  }


  function onMessage(msg as Ant.Message) as Void
  {
    var payload = msg.getPayload();

    if (msg.messageId == Ant.MSG_ID_BROADCAST_DATA)
    {
      if (payload.size() < 8) { return; }

      if (configuredDeviceId == 0 && lockedDeviceNumber == 0 && msg.deviceNumber != 0)
      {
        lockedDeviceNumber = msg.deviceNumber;
      }

      var pageNumber = payload[0] & 0xFF;
      if (pageNumber == PAGE_STANDARD_POWER)
      {
        var instantPower = (payload[6] & 0xFF) | ((payload[7] & 0xFF) << 8);
        if (instantPower == INVALID_POWER) { return; }

        var now = System.getTimer();
        var eventCount = payload[1] & 0xFF;
        lastPacketTime = now;

        if (lastEventCount == -1 || eventCount != lastEventCount)
        {
          currentPower = instantPower;
          lastEventCount = eventCount;
          lastEventChangeTime = now;
        }
        else
        {
          var stallElapsed = now - lastEventChangeTime;
          if (stallElapsed < 0 || stallElapsed > COAST_TIMEOUT_MS)
          {
            currentPower = 0;
          }
        }
      }
    }
    else if (msg.messageId == Ant.MSG_ID_CHANNEL_RESPONSE_EVENT)
    {
      if (payload.size() < 2) { return; }

      if ((payload[0] & 0xFF) == Ant.MSG_ID_RF_EVENT)
      {
        var eventCode = payload[1] & 0xFF;
        if (eventCode == Ant.MSG_CODE_EVENT_CHANNEL_CLOSED)
        {
          currentPower = null;
          lastEventCount = -1;
          var ch = channel;
          if (!isClosed && ch != null)
          {
            if (configuredDeviceId == 0 && lockedDeviceNumber > 0)
            {
              ch.setDeviceConfig(buildDeviceConfig(lockedDeviceNumber));
            }
            ch.open();
          }
        }
        else if (eventCode == Ant.MSG_CODE_EVENT_RX_FAIL_GO_TO_SEARCH)
        {
          currentPower = null;
          lastEventCount = -1;
        }
      }
    }
  }


  function getCurrentPower() as Number or Null
  {
    if (currentPower == null) { return null; }

    var elapsed = System.getTimer() - lastPacketTime;
    if (elapsed < 0 || elapsed > STALE_TIMEOUT_MS)
    {
      currentPower = null;
      lastEventCount = -1;
      return null;
    }

    return currentPower;
  }


  function release() as Void
  {
    isClosed = true;
    currentPower = null;
    lastEventCount = -1;

    var ch = channel;
    if (ch != null)
    {
      ch.release();
      channel = null;
    }
  }
}
