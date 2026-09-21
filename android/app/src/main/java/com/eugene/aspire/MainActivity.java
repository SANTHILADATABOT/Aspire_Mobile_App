package com.eugene.aspire;

import androidx.annotation.NonNull;

import android.os.Bundle;
import android.util.Log;
import android.os.Handler;
import android.os.Looper;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;
import com.hicling.clingsdk.ClingSdk;
import com.hicling.clingsdk.listener.OnBleListener;
import com.hicling.clingsdk.listener.OnNetworkListener;
import com.hicling.clingsdk.model.DayTotalDataModel;
import com.hicling.clingsdk.devicemodel.PERIPHERAL_USER_REMINDER_CONTEXT;
import com.hicling.clingsdk.database.ClingDataBaseUtil;
import com.hicling.clingsdk.database.util.ClingDbMedecineInfoUtil;
import com.hicling.clingsdk.database.util.ClingDbMedecineRemindUtil;
import com.hicling.clingsdk.model.PillinfoStructureModel;
import com.hicling.clingsdk.model.PillReminderInforModel;
import android.content.SharedPreferences;
import org.json.JSONArray;
import org.json.JSONObject;
import android.content.Context;
import android.content.IntentFilter;
import android.os.Build;
import java.util.Date; // <-- Add this
import java.text.SimpleDateFormat; // <-- Add this
import java.util.TimeZone; // <-- Add this
import com.hicling.clingsdk.model.MinuteData;
import com.hicling.clingsdk.model.DeviceConfiguration;
import com.hicling.clingsdk.devicemodel.PERIPHERAL_DEVICE_INFO_CONTEXT;
import android.bluetooth.BluetoothDevice;
import java.lang.reflect.Method;
import com.hicling.clingsdk.bleservice.BluetoothDeviceInfo;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.pm.PackageManager;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Locale;
import android.Manifest;
import android.provider.Settings;
import android.net.Uri;
import android.content.Intent;
import android.content.BroadcastReceiver;
import android.bluetooth.le.BluetoothLeScanner;
import android.bluetooth.le.ScanCallback;
import android.bluetooth.le.ScanResult;
public class MainActivity extends FlutterActivity {
    private static final String TAG = "ClingSDK";
    private static final String METHOD_CHANNEL = "cling/methods";
    private static final String SCAN_CHANNEL = "cling/scan";
    private static final String MINUTE_CHANNEL = "cling/minute_data";
    //private static final String DAILY_CHANNEL = "cling/daily_total";
    private static final String DAILY_CHANNEL = "cling/daily_total";
    private static final String SYNC_STATUS_CHANNEL = "cling/sync_status";
    private static final int USER_ID = 876355;
    //private MethodChannel dailyMethodChannel;
    private boolean mbDeviceConnected = false;
    public static boolean mbDeviceConnecting = false;
    public static MethodChannel methodChannel;
    //public static boolean isSdkReady = false;
    private String pendingClingId = null;
    private boolean isTransportConnected = false;

    private boolean userDeniedOnce = false;
    private int latestBatteryLevel = -1;


    private final OnBleListener.OnDeviceConnectedListener deviceListener =
            new OnBleListener.OnDeviceConnectedListener() {
                @Override
                public void onDeviceConnected() {
                    Log.i(TAG, "✅ BLE transport connected");
                    mbDeviceConnected = true;
                    mbDeviceConnecting = false;

                    final String bondedName = ClingSdk.getBondClingDeviceName();
                    if (methodChannel != null) {
                        new Handler(Looper.getMainLooper()).post(() -> {
                            methodChannel.invokeMethod("onDeviceConnected", bondedName);
                        });
                    }

                    new Handler(Looper.getMainLooper()).postDelayed(() -> {
                        Log.i(TAG, "🔐 Secure channel ready, notifying Flutter");
                        ClingSdk.setPeripheralLanguage(
                                ClingSdk.CLING_DEVICE_LANGUAGE_TYPE_EN
                        );
                        ClingBleManager.notifyPaired(
                                ClingSdk.getBondClingDeviceName()
                        );
                    }, 1500);
                }

                @Override
                public void onDeviceDisconnected() {
                    Log.i(TAG, "❌Device Disconnected");
                    mbDeviceConnected = false;
                    mbDeviceConnecting = false;

                    if (methodChannel != null) {
                        new Handler(Looper.getMainLooper()).post(() -> {
                            methodChannel.invokeMethod("onDeviceDisconnected", null);
                        });
                    }
                }

                @Override
                public void onDeviceInfoReceived(Object o) {
                    PERIPHERAL_DEVICE_INFO_CONTEXT info =
                            (PERIPHERAL_DEVICE_INFO_CONTEXT) o;
                    if (info != null) {
                        latestBatteryLevel = info.batteryLevel;
                        Log.i(TAG, "🔋 DeviceInfo received → clingId=" + info.clingId + ", batteryLevel=" + latestBatteryLevel + "%");
                    }
                    String clingId = info != null ? info.clingId : null;
                    Log.i(TAG, "🔥DeviceInfo received → clingId=" + clingId);
                    if (clingId != null && !clingId.isEmpty()) {
                        getSharedPreferences("CLING_PREF", MODE_PRIVATE)
                                .edit()
                                .putString("CLING_ID", clingId)
                                .apply();
                        Log.i(TAG, "💾 ClingId saved in SharedPreferences=" + clingId);
                    }
                }
            };

    // ---------------- BLE DATA LISTENER ----------------
    private void safeRegisterReceiver(IntentFilter filter) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(
                    null,
                    filter,
                    Context.RECEIVER_NOT_EXPORTED
            );
        } else {
            registerReceiver(null, filter);
        }
    }

    private final OnBleListener.OnBleDataListener bleDataListener =
            new OnBleListener.OnBleDataListener() {
                @Override
                public void onDataSyncingMinuteData(Object o) {
                    if (!(o instanceof MinuteData)) return;
                    MinuteData data = (MinuteData) o;
                    long intTimestamp = data.getMinuteTimeStamp();
                    Date date = new Date(intTimestamp * 1000L);
                    SimpleDateFormat sdf =
                            new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US);
                    sdf.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
                    String formattedIST = sdf.format(date);
                    int wSteps = data.getwSteps();
                    int rSteps = data.getrSteps();
                    int sleepSecond = data.getSleepSecond();
                    int sleepState = data.getSleepState();
                    int heartRate = data.getHeartRate();
                    int isWear = data.getIsWear();
                    //int spo2 = data.getSpo2();
                    float spo2 = (float) data.getSpo2();
                    float hrv = (float) data.getHrv();
                    int bphp = data.bplp;
                    int bplp = data.bphp;
                    String sleepStateText;
                    switch (sleepState) {
                        case 3:
                            sleepStateText = "Deep Sleep";
                            break;
                        case 4:
                            sleepStateText = "Middle Sleep";
                            break;
                        case 2:
                            sleepStateText = "Light Sleep";
                            break;
                        case 1:
                            sleepStateText = "Awake";
                            break;
                        default:
                            sleepStateText = "Unknown";
                            break;
                    }
                    String formattedData =
                            "MinuteData:\n" +
                                    "timestamp: " + intTimestamp + "\n" +
                                    "formattedIST: " + formattedIST + "\n" +
                                    "walkSteps: " + wSteps + "\n" +
                                    "runSteps: " + rSteps + "\n" +
                                    "sleepSeconds: " + sleepSecond + "\n" +
                                    "sleepState: " + sleepStateText + "\n" +
                                    "heartRate: " + heartRate + "\n" +
                                    "is_wear: " + isWear + "\n" +
                                    "fspo2: " + spo2 + "\n" +
                                    "HRV: " + hrv + "\n" +
                                    "bp_high: " + bphp + "\n" +
                                    "bp_low: " + bplp;

                    Log.i("MINUTE_DATA", formattedData);
// ✅ ADD MAP (For Flutter Timer & API)
                    Map<String, Object> map = new HashMap<>();
                    map.put("timestamp", intTimestamp);
                    map.put("formattedIST", formattedIST);
                    map.put("walkSteps", wSteps);
                    map.put("runSteps", rSteps);
                    map.put("sleepSeconds", sleepSecond);
                    map.put("sleepState", sleepState);
                    map.put("heartRate", heartRate);
                    map.put("is_wear", isWear);
                    map.put("fspo2", spo2);
                    map.put("hrv", hrv);
                    map.put("bp_high", bphp);
                    map.put("bp_low", bplp);
                    Log.i("MINUTE", "Sending minute data → " + map);
                    if (ClingBleManager.getMinuteEventSink() != null) {
                        new Handler(Looper.getMainLooper()).post(() -> {
// ✅ Send MAP (for logic)
                            ClingBleManager
                                    .getMinuteEventSink()
                                    .success(map);
                        });
                    } else {
                        Log.e("FIALED_MINUTE_DATA",
                                "❌ MinuteEventSink is NULL (Flutter not listening)");
                    }
                }

                @Override
                public void onGotSosMessage() {
                    Log.w(TAG, "🚨 SOS message received");
                }

//                @Override
//                public void onDataSyncingProgress(Object o) {
//                    Log.i(TAG, "onDataSyncingProgress raw object: " + (o != null ? o.getClass().getName() + " -> " + o : "null"));
//                    int current = 0;
//                    int total = 0;
//                    if (o instanceof int[]) {
//                        int[] progress = (int[]) o;
//                        if (progress.length >= 2) {
//                            current = progress[0];
//                            total = progress[1];
//                        } else if (progress.length == 1) {
//                            current = progress[0];
//                        }
//                    } else if (o instanceof Integer) {
//                        current = (Integer) o;
//                    } else if (o instanceof Number) {
//                        current = ((Number) o).intValue();
//                    } else if (o instanceof Map) {
//                        Map<?, ?> map = (Map<?, ?>) o;
//                        if (map.containsKey("current") && map.get("current") != null) {
//                            try {
//                                current = Integer.parseInt(map.get("current").toString());
//                            } catch (Exception ignored) {
//                            }
//                        }
//                        if (map.containsKey("total") && map.get("total") != null) {
//                            try {
//                                total = Integer.parseInt(map.get("total").toString());
//                            } catch (Exception ignored) {
//                            }
//                        }
//                    }
//
//                    double ratio = (total > 0) ? Math.min(1.0, Math.max(0.0, (double) current / (double) total)) : 0.0;
//                    int percentage = (int) Math.round(ratio * 100);
//                    Log.i(TAG, "Syncing progress: { current = " + current + "; total = " + total + "; percentage = " + percentage + "% }");
//
//                    if (methodChannel != null) {
//                        final Map<String, Object> progressData = new HashMap<>();
//                        progressData.put("type", "sync_progress");
//                        progressData.put("current", current);
//                        progressData.put("total", total);
//                        progressData.put("progress", ratio);
//                        progressData.put("percentage", percentage);
//                        progressData.put("status", "syncing");
//                        new Handler(Looper.getMainLooper()).post(() -> {
//                            methodChannel.invokeMethod("onSyncProgress", progressData);
//                            Log.i(TAG, "Sent onSyncProgress to Flutter: " + percentage + "%");
//                        });
//                    }
//                }

                @Override
                public void onDataSyncingProgress(Object o) {
                    Log.i(
                            TAG,
                            "🔥 WATCH SYNC PROGRESS RAW = "
                                    + (o == null
                                    ? "NULL"
                                    : "class=" + o.getClass().getName()
                                      + " value=" + o)
                    );

                    if (o == null) {
                        return;
                    }

                    int percentage = 0;
                    int current = 0;
                    int total = 0;

                    if (o instanceof Map) {
                        Map<?, ?> map = (Map<?, ?>) o;
                        if (map.containsKey("percentage")) {
                            Object p = map.get("percentage");
                            if (p instanceof Number) percentage = ((Number) p).intValue();
                        } else if (map.containsKey("current") && map.containsKey("total")) {
                            Object c = map.get("current");
                            Object t = map.get("total");
                            if (c instanceof Number) current = ((Number) c).intValue();
                            if (t instanceof Number) total = ((Number) t).intValue();
                            if (total > 0) percentage = (int) Math.round(((double) current / total) * 100.0);
                        }
                    } else if (o instanceof Number) {
                        percentage = ((Number) o).intValue();
                    } else {
                        try {
                            String str = o.toString().trim();
                            if (str.contains("/")) {
                                String[] parts = str.split("/");
                                current = Integer.parseInt(parts[0].trim());
                                total = Integer.parseInt(parts[1].trim());
                                if (total > 0) percentage = (int) Math.round(((double) current / total) * 100.0);
                            } else {
                                percentage = Integer.parseInt(str);
                            }
                        } catch (Exception e) {
                            Log.e(TAG, "❌ Cannot parse watch sync progress: " + o, e);
                            return;
                        }
                    }

                    percentage = Math.max(0, Math.min(100, percentage));
                    final int watchPercentage = percentage;
                    final int finalCurrent = current;
                    final int finalTotal = total;

                    Log.i(TAG, "⌚ REAL WATCH SYNC PROGRESS = " + watchPercentage + "% (current=" + finalCurrent + ", total=" + finalTotal + ")");

                    if (methodChannel != null) {
                        final Map<String, Object> progressData = new HashMap<>();
                        progressData.put("type", "sync_progress");
                        progressData.put("percentage", watchPercentage);
                        progressData.put("progress", watchPercentage / 100.0);
                        progressData.put("current", finalCurrent);
                        progressData.put("total", finalTotal);
                        progressData.put("status", "syncing");

                        new Handler(Looper.getMainLooper()).post(() -> {
                            methodChannel.invokeMethod("onSyncProgress", progressData);
                            Log.i(TAG, "📤 Sent REAL watch progress to Flutter: " + watchPercentage + "%");
                        });
                    }
                }

                @Override
                public void onDataSyncedFromDevice() {
                    Log.i(TAG, "Data synced from device successfully");
                    applyDeviceConfiguration();
                    if (ClingBleManager.getSyncStatusSink() != null) {
                        new Handler(Looper.getMainLooper()).post(() ->
                                ClingBleManager
                                        .getSyncStatusSink()
                                        .success("{\"status\":\"SYNC_COMPLETED\"}")
                        );
                    }
                    if (methodChannel != null) {
                        new Handler(Looper.getMainLooper()).post(() -> {
                            Map<String, Object> progressData = new HashMap<>();
                            progressData.put("type", "sync_progress");
                            progressData.put("progress", 1.0);
                            progressData.put("percentage", 100);
                            progressData.put("status", "completed");
                            methodChannel.invokeMethod("onSyncProgress", progressData);
                            Log.i(TAG, "Sent onSyncProgress (completed) to Flutter");
                        });
                    }
                }
//                @Override
//                public void onGetDayTotalData(DayTotalDataModel data) {
//                    if (data == null) return;
//                    long dayTimestamp = data.mDayBeginTime;
//                    int sleep = data.mSleepTotal;
//                    int step = data.mStepTotal;
//                    int hr = data.mHeartRate;
//                    int bplp = data.mnBPlp;
//                    int bphp = data.mnBPhp;
//                    int mnSpo2 = data.mnSpo2;
//                    float mdHrv = (float) data.mdHrv;
//                    Map<String, Object> map = new HashMap<>();
//                    map.put("timestamp", dayTimestamp);
//                    map.put("totalSleep", sleep);
//                    map.put("totalSteps", step);
//                    map.put("heartRate", hr);
//                    map.put("iBPLow", bplp);
//                    map.put("iBPHigh", bphp);
//                    map.put("spo2", mnSpo2);
//                    map.put("hrv", mdHrv);
//                    Log.i("DAILY_TOTAL_DATA", "Sending daily data → " + map);
//                    if (ClingBleManager.getDailyEventSink() != null) {
//
//                        new Handler(Looper.getMainLooper()).post(() ->
//                                ClingBleManager
//                                        .getDailyEventSink()
//                                        .success(map)
//                        );
//                    } else {
//                        Log.e("FAILED_DAILYDATA", "❌ DailyEventSink is NULL");
//                    }
//                }

                @Override
                public void onGetDayTotalData(DayTotalDataModel data) {


                    Log.e("DAY_MODEL_FIELDS", "🔥🔥🔥 onGetDayTotalData CALLED 🔥🔥🔥");

                    if (data == null) {
                        Log.e("DAY_MODEL_FIELDS", "❌ data is NULL");
                        return;
                    }

                    Log.e("DAY_MODEL_FIELDS", "Class = " + data.getClass().getName());

                    dumpObjectFields(data);

                    // =========================================================
                    // Values available directly from Android DayTotalDataModel
                    // =========================================================

                    long daybeginTime = data.mDayBeginTime;

                    int totalSleep = data.mSleepTotal;

                    int totalSteps = data.mStepTotal;

                    int heartRate = data.mHeartRate;

                    int bpLow = data.mnBPlp;

                    int bpHigh = data.mnBPhp;

                    int walkSteps = data.mWstepTotal;

                    int runSteps = data.mRstepTotal;

                    double caloriesTotal = data.mCaloriesTotal;

                    int distanceTotal = data.mDistanceTotal;

                    float sleepEfficent = data.mSleepEfficent;

                    int spo2 = data.mnSpo2;


                    // =========================================================
                    // Format daybeginTime exactly like iOS
                    // =========================================================

                    Date dailyDate =
                            new Date(daybeginTime * 1000L);

                    SimpleDateFormat dateFormatter =
                            new SimpleDateFormat(
                                    "yyyy-MM-dd HH:mm:ss",
                                    Locale.US
                            );

                    dateFormatter.setTimeZone(
                            TimeZone.getTimeZone("Asia/Kolkata")
                    );

                    String formattedISTDaily =
                            dateFormatter.format(dailyDate);


                    // =========================================================
                    // Try to get fields which are not directly available
                    // in DayTotalDataModel
                    // =========================================================

                    Object iBPTime = getFieldValue(
                            data,
                            "mIBPTime",
                            "miBPTime",
                            "iBPTime"
                    );

                    Object sleepLight = getFieldValue(
                            data,
                            "mSleepLight",
                            "sleepLight"
                    );

                    Object sleepSound = getFieldValue(
                            data,
                            "mSleepSound",
                            "sleepSound"
                    );

//                    Object bWear = getFieldValue(
//                            data,
//                            "mBWear",
//                            "bWear",
//                            "isWear",
//                            "mIsWear"
//                    );

                    Object bWearObj = getFieldValue(
                            data,
                            "mBWear",
                            "bWear",
                            "isWear",
                            "mIsWear"
                    );

                    Boolean bWear = null;

                    if (bWearObj instanceof Boolean) {
                        bWear = (Boolean) bWearObj;
                    } else if (bWearObj != null) {
                        bWear = Boolean.valueOf(bWearObj.toString());
                    }

                    Object weightkg = getFieldValue(
                            data,
                            "mWeightkg",
                            "weightkg",
                            "mWeightKg",
                            "weightKg"
                    );

                    Object iWeightTime = getFieldValue(
                            data,
                            "mIWeightTime",
                            "iWeightTime"
                    );


                    // =========================================================
                    // PRINT - EXACT SAME ORDER AS iOS
                    // =========================================================

                    Log.i("DAILY_TOTAL_DATA",
                            "Systolic Blood Pressure: " + bpHigh);

                    Log.i("DAILY_TOTAL_DATA",
                            "Diastolic Blood Pressure: " + bpLow);

                    Log.i("DAILY_TOTAL_DATA",
                            "daybeginTime: " + daybeginTime);

                    Log.i("DAILY_TOTAL_DATA",
                            "formattedISTDaily: " + formattedISTDaily);

                    Log.i("DAILY_TOTAL_DATA",
                            "iBPTime: " + iBPTime);

                    Log.i("DAILY_TOTAL_DATA",
                            "Spo2: " + spo2);

                    Log.i("DAILY_TOTAL_DATA",
                            "total sleep seconds: " + totalSleep);

                    Log.i("DAILY_TOTAL_DATA",
                            "walk steps: " + walkSteps
                                    + ", run steps: " + runSteps
                                    + ", total steps: " + totalSteps);

                    Log.i("DAILY_TOTAL_DATA",
                            "total calories: " + caloriesTotal);

                    Log.i("DAILY_TOTAL_DATA",
                            "distance: " + distanceTotal);

                    Log.i("DAILY_TOTAL_DATA",
                            "heart rate: " + heartRate);

                    Log.i("DAILY_TOTAL_DATA",
                            "sleepLight: " + sleepLight);

                    Log.i("DAILY_TOTAL_DATA",
                            "sleepSound: " + sleepSound);

                    Log.i("DAILY_TOTAL_DATA",
                            "sleepEfficent: " + sleepEfficent);

                    Log.i("DAILY_TOTAL_DATA",
                            "heartRate: " + heartRate);

                    Log.i("DAILY_TOTAL_DATA",
                            "bWear: " + bWear);

                    Log.i("DAILY_TOTAL_DATA",
                            "weightkg: " + weightkg);

                    Log.i("DAILY_TOTAL_DATA",
                            "iWeightTime: " + iWeightTime);


                    // =========================================================
                    // CREATE MAP FOR FLUTTER
                    // =========================================================

                    Map<String, Object> map = new HashMap<>();

                    map.put("daybeginTime", daybeginTime);

                    map.put("totalSleep", totalSleep);

                    map.put("walkSteps", walkSteps);

                    map.put("runSteps", runSteps);

                    map.put("totalSteps", totalSteps);

                    map.put("caloriesTotal", caloriesTotal);

                    map.put("distanceTotal", distanceTotal);

                    map.put("heartRate", heartRate);

                    map.put("sleepEfficent", sleepEfficent);

                    map.put("iBPLow", bpLow);

                    map.put("iBPHigh", bpHigh);

                    map.put("spo2", spo2);


                    // Add optional fields if they exist
                    if (iBPTime != null) {
                        map.put("iBPTime", iBPTime);
                    }

                    if (sleepLight != null) {
                        map.put("sleepLight", sleepLight);
                    }

                    if (sleepSound != null) {
                        map.put("sleepSound", sleepSound);
                    }

                    if (bWear != null) {
                        map.put("is_wear", bWear);
                    }

                    if (weightkg != null) {
                        map.put("weightkg", weightkg);
                    }

                    if (iWeightTime != null) {
                        map.put("iWeightTime", iWeightTime);
                    }


                    // =========================================================
                    // SEND TO FLUTTER
                    // =========================================================

                    Log.i(
                            "" +
                                    "",
                            "Sending daily data → " + map
                    );

                    if (ClingBleManager.getDailyEventSink() != null) {

                        new Handler(Looper.getMainLooper()).post(() ->
                                ClingBleManager
                                        .getDailyEventSink()
                                        .success(map)
                        );

                    } else {

                        Log.e(
                                "FAILED_DAILYDATA",
                                "❌ DailyEventSink is NULL"
                        );
                    }
                }

                private Object getFieldValue(
                        Object object,
                        String... fieldNames
                ) {

                    if (object == null) {
                        return null;
                    }

                    Class<?> clazz = object.getClass();

                    for (String fieldName : fieldNames) {

                        try {

                            java.lang.reflect.Field field =
                                    clazz.getDeclaredField(fieldName);

                            field.setAccessible(true);

                            return field.get(object);

                        } catch (NoSuchFieldException e) {

                            // Try the next possible field name

                        } catch (Exception e) {

                            Log.e(
                                    "DAILY_TOTAL_DATA",
                                    "❌ Unable to read field: " + fieldName,
                                    e
                            );
                        }
                    }

                    return null;
                }   // closes getFieldValue()

            };

    private void dumpObjectFields(Object object) {

        if (object == null) {
            Log.e("DAY_MODEL_FIELDS", "Object is NULL");
            return;
        }

        Class<?> clazz = object.getClass();

        Log.i(
                "DAY_MODEL_FIELDS",
                "Class = " + clazz.getName()
        );

        java.lang.reflect.Field[] fields =
                clazz.getDeclaredFields();

        for (java.lang.reflect.Field field : fields) {

            try {

                field.setAccessible(true);

                Object value = field.get(object);

                Log.i(
                        "DAY_MODEL_FIELDS",
                        field.getName() + " = " + value
                );

            } catch (Exception e) {

                Log.e(
                        "DAY_MODEL_FIELDS",
                        "Cannot read " + field.getName(),
                        e
                );
            }
        }
    }



    private BroadcastReceiver bluetoothReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            final String action = intent.getAction();

            if (BluetoothAdapter.ACTION_STATE_CHANGED.equals(action)) {
                int state = intent.getIntExtra(
                        BluetoothAdapter.EXTRA_STATE,
                        BluetoothAdapter.ERROR
                );

                if (methodChannel == null) return; // ✅ safety check

                new Handler(Looper.getMainLooper()).post(() -> {
                    if (state == BluetoothAdapter.STATE_OFF) {
                        mbDeviceConnected = false;
                        mbDeviceConnecting = false;
                        methodChannel.invokeMethod("bluetoothOff", null);
                    } else if (state == BluetoothAdapter.STATE_ON) {
                        methodChannel.invokeMethod("bluetoothOn", null);
                    }
                });
            }
        }
    };


    private void applyDeviceConfiguration() {
        try {

            ClingSdk.setPeripheralLanguage(ClingSdk.CLING_DEVICE_LANGUAGE_TYPE_EN);

            DeviceConfiguration devCfg = new DeviceConfiguration();
            // Explicitly set language to English to override the default "zh-cn" (1) in DeviceConfiguration constructor
            devCfg.language = ClingSdk.CLING_DEVICE_LANGUAGE_TYPE_EN; // 0
            devCfg.sDeviceLanguage = "en-us";

            devCfg.nTouchEn = 1;
            devCfg.bActFlipWristEn = 1;
            devCfg.bActTapEn = 1;       // tap to wake
            devCfg.nActTaptimes = 1;    // tap count
            devCfg.bActHoldEn = 1;
            devCfg.nActHoldInterval = 1; // ✅ MUST be 1 or 3
            // Navigation wake
            devCfg.bNavTapEn = 1;
            devCfg.nNavTapTimes = 1;    // ✅ recommended
            devCfg.bNavShakeWrist = 1;
            // Screen timeout
            devCfg.nScreenOffNormal = 10;
            devCfg.nScreenOffHR = 10;
            // HR
            devCfg.hrDayInterval = 15;
            devCfg.hrNightInterval = 30;
            devCfg.nHrBroadcast = 1;
            devCfg.bStreamingEnOnFG = 1;
            // Idle alert
            devCfg.bIdleAlertEn = 1;
            devCfg.idleAlertInterval = 30;
            devCfg.idleAlertHourStart = 13;
            devCfg.idleAlertHourEnd = 15;
            // Auto SPO2 + BP
            devCfg.nAutoBOEn = 1;
            devCfg.nAutoBPEn = 1;
            // Screen timeout (important)
            devCfg.nScreenOffNormal = 20;
            devCfg.nScreenOffHR = 20;
            devCfg.nVocSampleRate = 1;
            Log.d("spo2", "Auto BO Enabled: " + devCfg.nAutoBOEn);
            Log.d("bp", "Auto BP Enabled: " + devCfg.nAutoBPEn);
            Log.d("touch_screen", "touch Enabled: " + devCfg.bActTapEn);
            Log.d("nav_tap", "NavTap" + devCfg.bNavTapEn);
            Log.d("tap_times", "taptimes" + devCfg.nActTaptimes);
            Log.d("touchscreen", "touchscreen" + devCfg.nTouchEn);
            Log.d("ClingConfig", "Full Device Config: " + devCfg);
            ClingSdk.setPerpheralConfiguration(devCfg);
            // Set again after configuration
            ClingSdk.setPeripheralLanguage(ClingSdk.CLING_DEVICE_LANGUAGE_TYPE_EN);
            Log.d("ClingConfig", "✅ Configuration applied successfully");

            // ⏰ Resync saved smart alarms to device alongside config
            resyncSavedAlarms();
            resyncSavedMedsAlarms();

        } catch (Exception e) {
            Log.e("ClingConfig", "❌ Failed to apply device configuration", e);
        }
    }

    /**
     * Converts a Sunday-indexed-0 bitmask (used in Flutter) to a Monday-indexed-0 bitmask (used by the Cling watch).
     *
     * Flutter (Sunday-index-0):
     * Sunday=1, Monday=2, Tuesday=4, Wednesday=8, Thursday=16, Friday=32, Saturday=64
     *
     * Cling Watch (Monday-index-0):
     * Monday=1, Tuesday=2, Wednesday=4, Thursday=8, Friday=16, Saturday=32, Sunday=64
     */
    private int convertWeekdayToNative(int flutterWeekday) {
        if (flutterWeekday == 127) return 127;
        int nativeWeekday = 0;
        if ((flutterWeekday & 1) != 0) nativeWeekday |= 64;   // Sun (bit 0 -> bit 6)
        if ((flutterWeekday & 2) != 0) nativeWeekday |= 1;    // Mon (bit 1 -> bit 0)
        if ((flutterWeekday & 4) != 0) nativeWeekday |= 2;    // Tue (bit 2 -> bit 1)
        if ((flutterWeekday & 8) != 0) nativeWeekday |= 4;    // Wed (bit 3 -> bit 2)
        if ((flutterWeekday & 16) != 0) nativeWeekday |= 8;   // Thu (bit 4 -> bit 3)
        if ((flutterWeekday & 32) != 0) nativeWeekday |= 16;  // Fri (bit 5 -> bit 4)
        if ((flutterWeekday & 64) != 0) nativeWeekday |= 32;  // Sat (bit 6 -> bit 5)
        return nativeWeekday;
    }

    /**
     * Reads saved alarms from SharedPreferences and pushes them to the Cling device.
     * Called automatically inside applyDeviceConfiguration() on every connect/sync.
     */
    private void resyncSavedAlarms() {
        resyncAllWatchAlarms();
    }

    private void clearWatchMedsAlarms() {
        try {
            java.lang.reflect.Field field = ClingSdk.class.getDeclaredField("mClingCommService");
            field.setAccessible(true);
            Object commService = field.get(null);
            if (commService != null) {
                java.lang.reflect.Method method = commService.getClass().getMethod("clearPillReminder");
                method.invoke(commService);
                Log.i(TAG, "💊 Watch pill reminders cleared via reflection");
            } else {
                Log.w(TAG, "⚠️ mClingCommService is null, cannot clear watch pill reminders");
            }
        } catch (Exception e) {
            Log.e(TAG, "❌ Failed to clear watch pill reminders via reflection", e);
        }
    }

    private void resyncSavedMedsAlarms() {
        try {
            // 1. Clear database and device reminders
            ClingDbMedecineRemindUtil.getInstance().clearAllRemind();
            ClingDbMedecineInfoUtil.getInstance().clearAllPills(USER_ID);
            clearWatchMedsAlarms();

            SharedPreferences prefs = getSharedPreferences("ALARM_PREF", MODE_PRIVATE);
            String medsJson = prefs.getString("MEDS_ALARM_LIST", "[]");
            JSONArray medsArr = new JSONArray(medsJson);
            Log.i(TAG, "💊 resyncSavedMedsAlarms: Loading " + medsArr.length() + " medication alarms");

            int activeCount = 0;
            for (int i = 0; i < medsArr.length(); i++) {
                JSONObject obj = medsArr.getJSONObject(i);
                if (!obj.optBoolean("isEnable", false)) continue;

                int hour = obj.optInt("hour", 0);
                int minute = obj.optInt("minute", 0);
                int flutterWeekday = obj.optInt("weekday", 127);
                if (flutterWeekday == 0) {
                    continue;
                }

                // Unique ID for the pill and reminder
                int pillId = i + 1;
                int reminderId = i + 1;

                // Get name of the first medicine or default to "Meds"
                String medsName = "Meds";
                JSONArray medsList = obj.optJSONArray("medicines");
                if (medsList != null && medsList.length() > 0) {
                    medsName = medsList.getJSONObject(0).optString("name", "Meds");
                }

                // 2. Save PillinfoStructureModel
                PillinfoStructureModel pill = new PillinfoStructureModel();
                pill.setPillID(pillId);
                pill.setName(medsName);
                pill.setTimes(1.0f);
                pill.setTotalNumber(100.0f);
                pill.setRemainNumber(100.0f);
                pill.setTake_days(30.0f);
                ClingSdk.saveRemiderPillInfo(pill, USER_ID);

                // 3. Save PillReminderInforModel
                PillReminderInforModel reminder = new PillReminderInforModel();
                reminder.setReminderID(reminderId);
                reminder.setLocalID(reminderId);
                reminder.setHour(hour);
                reminder.setMinute(minute);
                reminder.setWeekday(convertWeekdayToNative(flutterWeekday));
                reminder.setPillIDS(String.valueOf(pillId));
                ClingSdk.saveReminder(reminder);

                activeCount++;
                Log.i(TAG, "💊 Added pill reminder: " + hour + ":" + minute + " name=" + medsName + " weekday=" + convertWeekdayToNative(flutterWeekday));
            }

            // 4. Send all pill reminders to the watch (with a 1000ms delay to prevent BLE queue collision)
            if (activeCount > 0) {
                final int finalActiveCount = activeCount;
                new Handler(Looper.getMainLooper()).postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            ClingSdk.sendReminder();
                            Log.i(TAG, "💊 resyncSavedMedsAlarms: Sent " + finalActiveCount + " active pill reminders to watch");
                        } catch (Exception e) {
                            Log.e(TAG, "❌ Failed to send pill reminders to watch", e);
                        }
                    }
                }, 1000);
            } else {
                Log.i(TAG, "💊 resyncSavedMedsAlarms: No active pill reminders to send (cleared)");
            }

        } catch (Exception e) {
            Log.e(TAG, "❌ resyncSavedMedsAlarms failed", e);
        }
    }



    /**
     * Syncs regular alarms to the watch as smart alarms.
     */
    private void resyncAllWatchAlarms() {
        try {
            ClingDataBaseUtil db = ClingDataBaseUtil.getInstance();
            db.removeAllReminder();

            PERIPHERAL_USER_REMINDER_CONTEXT lastReminder = null;
            int totalAlarmCount = 0;

            // 1. Load regular alarms from shared preferences
            SharedPreferences prefs = getSharedPreferences("ALARM_PREF", MODE_PRIVATE);
            String alarmsJson = prefs.getString("ALARM_LIST", "[]");
            JSONArray alarmsArr = new JSONArray(alarmsJson);
            Log.i(TAG, "⏰ resyncAllWatchAlarms: Loading " + alarmsArr.length() + " regular alarms");
            for (int i = 0; i < alarmsArr.length(); i++) {
                JSONObject obj = alarmsArr.getJSONObject(i);
                if (!obj.optBoolean("isEnable", false)) continue;

                PERIPHERAL_USER_REMINDER_CONTEXT reminder = new PERIPHERAL_USER_REMINDER_CONTEXT();
                reminder.hour = obj.optInt("hour", 0);
                reminder.minute = obj.optInt("minute", 0);
                reminder.name = obj.optString("name", "Alarm");
                int flutterWeekday = obj.optInt("weekday", 127);
                reminder.weekday = convertWeekdayToNative(flutterWeekday);
                reminder.bRepeatDaily = (flutterWeekday == 127);
                reminder.isEnable = true;
                reminder.isOclockAlarm = false;

                db.addReminder(reminder);
                lastReminder = reminder;
                totalAlarmCount++;
            }

            // 2. Send all compiled smart alarms to the watch in a single transaction
            if (lastReminder != null) {
                ClingSdk.addPerpheralReminderInfo(lastReminder);
                Log.i(TAG, "⏰ Sent " + totalAlarmCount + " regular alarms to watch. Last: " + lastReminder.hour + ":" + lastReminder.minute);
            } else {
                ClingSdk.clearPeripheralReminderInfo();
                Log.i(TAG, "⏰ Cleared all regular alarms on watch");
            }
        } catch (Exception e) {
            Log.e(TAG, "❌ Failed to resync regular alarms", e);
        }
    }

    private void testRawBle() {
        Log.e("RAW_BLE", "RAW SCAN STARTED");
        BluetoothAdapter adapter =
                BluetoothAdapter.getDefaultAdapter();

        if (adapter == null) {
            Log.e("RAW_BLE", "BluetoothAdapter is NULL");
            return;
        }

        BluetoothLeScanner scanner =
                adapter.getBluetoothLeScanner();

        if (scanner == null) {
            Log.e("RAW_BLE", "BluetoothLeScanner is NULL");
            return;
        }

        scanner.startScan(new ScanCallback() {

            @Override
            public void onScanResult(
                    int callbackType,
                    ScanResult result) {

                BluetoothDevice device =
                        result.getDevice();

                Log.e(
                        "RAW_BLE",
                        "NAME=" + device.getName()
                                + " MAC=" + device.getAddress()
                                + " RSSI=" + result.getRssi()
                );
            }
        });
    }
    private void openAppSettings() {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
        intent.setData(Uri.parse("package:" + getPackageName()));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        startActivity(intent);
    }

    /* =======================================================
    ACTIVITY
    ======================================================= */
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
// 1️⃣ Register listeners BEFORE init
        IntentFilter filter = new IntentFilter(BluetoothAdapter.ACTION_STATE_CHANGED);
        registerReceiver(bluetoothReceiver, filter);
        ClingSdk.setBleDataListener(bleDataListener);
        ClingSdk.setDeviceConnectListener(deviceListener);
        initSdk();
        gattHookHandler.postDelayed(gattHookRunnable, 3000);
    }
    /* =======================================================
    SDK INIT + AUTO RECONNECT (ONLY HERE)
    ======================================================= */
    private void initSdk() {

        ClingSdk.init(
                getApplicationContext(),
                "hcd63181795a40632",
                "d10ae3484a466b9364dc1e076c33e85e",
                new OnNetworkListener() {
                    @Override
                    public void onSucceeded(Object o, Object o1) {
                        Log.i(TAG, "SDK init success");
                        ClingSdk.enableDebugMode(true);
                        ClingSdk.setUserId(USER_ID);
                    }
                    @Override
                    public void onFailed(int code, String msg) {
                        Log.e(TAG, "SDK init failed: " + msg);
                    }
                }
        );

//ClingSdk.start(getApplicationContext());
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            try {
                ClingSdk.start(this);
            } catch (SecurityException e) {
                Log.e(TAG, "Receiver export crash handled for Android 13+", e);
            }
        } else {
            ClingSdk.start(this);
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode,
                                           String[] permissions,
                                           int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);

        if (requestCode == 2001) {

            boolean granted = true;
            boolean shouldShowRationale = false;

            for (int i = 0; i < grantResults.length; i++) {
                if (grantResults[i] != PackageManager.PERMISSION_GRANTED) {
                    granted = false;
                    if (shouldShowRequestPermissionRationale(permissions[i])) {
                        shouldShowRationale = true;
                    }
                }
            }

            if (granted) {
                userDeniedOnce = false;
                Log.e(
                        "VIVO_DEBUG",
                        "FLUTTER REQUESTED STARTSCAN"
                );
                testRawBle();
                new Handler(Looper.getMainLooper()).postDelayed(() -> {
                    ClingBleManager.startScan();
                }, 500);
            } else {
                if (!shouldShowRationale) {
                    // System forcibly denied without popup (e.g. user selected "Don't ask again")
                    openAppSettings();
                } else {
                    userDeniedOnce = true;
                }
            }
        }
    }
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        methodChannel = new MethodChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                METHOD_CHANNEL
        );
        methodChannel.setMethodCallHandler((call, result) -> {
            try {
                switch (call.method) {
                    case "isBluetoothOn":
                        BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
                        boolean isOn = adapter != null && adapter.isEnabled();
                        result.success(isOn);
                        break;
                    case "openBluetoothSettings":
                        Intent intent = new Intent(android.provider.Settings.ACTION_BLUETOOTH_SETTINGS);
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                        startActivity(intent);
                        result.success(null);
                        break;
                    case "startScan":

                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {

                            boolean scanGranted =
                                    checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN)
                                            == PackageManager.PERMISSION_GRANTED;

                            boolean connectGranted =
                                    checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT)
                                            == PackageManager.PERMISSION_GRANTED;


                            if (!scanGranted || !connectGranted) {

                                requestPermissions(new String[]{
                                        Manifest.permission.BLUETOOTH_SCAN,
                                        Manifest.permission.BLUETOOTH_CONNECT
                                }, 2001);

                                result.error("NO_PERMISSION", "Bluetooth permission not granted", null);
                                return;
                            }

                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {

                            boolean locationGranted =
                                    checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)
                                            == PackageManager.PERMISSION_GRANTED;

                            if (!locationGranted) {

                                requestPermissions(new String[]{
                                        Manifest.permission.ACCESS_FINE_LOCATION
                                }, 2001);

                                result.error("NO_PERMISSION", "Location permission not granted", null);
                                return;
                            }

                            // Check if Location Service is ON
                            android.location.LocationManager locationManager = (android.location.LocationManager) getSystemService(android.content.Context.LOCATION_SERVICE);
                            boolean isGpsEnabled = false;
                            boolean isNetworkEnabled = false;
                            if (locationManager != null) {
                                isGpsEnabled = locationManager.isProviderEnabled(android.location.LocationManager.GPS_PROVIDER);
                                isNetworkEnabled = locationManager.isProviderEnabled(android.location.LocationManager.NETWORK_PROVIDER);
                            }
                            if (!isGpsEnabled && !isNetworkEnabled) {
                                result.error("LOCATION_DISABLED", "Location services must be enabled", null);
                                return;
                            }
                        }
                        Log.e(
                                "VIVO_DEBUG",
                                "FLUTTER REQUESTED STARTSCAN"
                        );
                        testRawBle();
                        //ClingBleManager.startScan();
                        new Handler(Looper.getMainLooper()).postDelayed(() -> {
                            ClingBleManager.startScan();
                        }, 500);
                        result.success(null);
                        break;
                    case "connect":
                        ClingBleManager.connect(call.argument("name"));
// ClingBleManager.connect(call.argument("name"), this);
                        result.success(null);
                        break;
                    case "connectQrDevice":
                        ClingBleManager.connectQrDevice(call.argument("qrPayload"), call.argument("deviceId"));
                        result.success(null);
                        break;
                    case "registerDeviceByQr": {
                        String scanCode = call.argument("scanCode");
                        if (scanCode == null || scanCode.trim().isEmpty()) {
                            result.error("INVALID_ARGUMENTS", "Scan code is empty", null);
                            break;
                        }
                        Log.i("CLING_QR", "[CLING_QR] Raw scan code received in Android MainActivity");
                        boolean accepted = ClingBleManager.registerDeviceByQr(scanCode);
                        if (accepted) {
                            Log.i("CLING_QR", "[CLING_QR] SDK accepted QR");
                            result.success(true);
                        } else {
                            Log.w("CLING_QR", "[CLING_QR] SDK rejected QR");
                            result.error("INVALID_CLING_QR", "This QR code is not a valid Cling device authorization code.", null);
                        }
                        break;
                    }
                    case "deregister":
                        Log.i(TAG, "🗑️ Clearing CLING_ID from SharedPreferences and deregistering device");
                        getSharedPreferences("CLING_PREF", MODE_PRIVATE)
                                .edit()
                                .clear()
                                .apply();
                        mbDeviceConnected = false;
                        mbDeviceConnecting = false;
                        ClingBleManager.deregisterDevice();
                        result.success(null);
                        break;
                    case "clearNativeCache":
                        Log.i(TAG, "🧹 Local Logout: Clearing native device maps and database to simulate uninstall amnesia");
                        getSharedPreferences("CLING_PREF", MODE_PRIVATE)
                                .edit()
                                .clear()
                                .apply();
                        ClingBleManager.clearNativeCache();
                        result.success(null);
                        break;
                    case "stopScan":
                        ClingBleManager.stopScan();
                        result.success(null);
                        break;
                    case "checkBonded": {
                        boolean bonded = ClingSdk.isAccountBondWithCling();
                        String bondedClingId = ClingSdk.getBondClingDeviceName();
                        Map<String, Object> map = new HashMap<>();
                        map.put("isBonded", bonded);
                        map.put("clingId", bondedClingId);
                        result.success(map);
                        break;
                    }
                    case "getConnectionState": {
                        int state = mbDeviceConnected ? 3 : (mbDeviceConnecting ? 1 : 0);
                        Map<String, Object> map = new HashMap<>();
                        map.put("state", state);
                        result.success(map);
                        break;
                    }
                    case "autoReconnect": {
                        String clingId = call.argument("clingId");
                        if (clingId == null || clingId.isEmpty() || clingId.equalsIgnoreCase("Cling Watch")) {
                            clingId = getSharedPreferences("CLING_PREF", MODE_PRIVATE).getString("CLING_ID", null);
                        }
                        if (mbDeviceConnected) {
                            Log.i(TAG, "✅ Device already connected in autoReconnect → notifying paired & ready for sync");
                            String devName = ClingSdk.getBondClingDeviceName();
                            ClingBleManager.notifyPaired(devName != null && !devName.isEmpty() ? devName : clingId);
                            result.success(null);
                            break;
                        }
                        if (mbDeviceConnecting) {
                            Log.i(TAG, "⏳ Connection already in progress → skipping duplicate autoReconnect");
                            result.success(null);
                            break;
                        }
                        mbDeviceConnecting = true;
                        if (methodChannel != null) {
                            methodChannel.invokeMethod("onDeviceConnecting", null);
                        }
                        Log.i(TAG, "🔄 Starting autoReconnect for clingId: " + clingId);

                        final String finalClingId = clingId;

                        // 12-second watchdog timer: reset mbDeviceConnecting if connection did not complete
                        new Handler(Looper.getMainLooper()).postDelayed(() -> {
                            if (!mbDeviceConnected && mbDeviceConnecting) {
                                Log.w(TAG, "⏱️ autoReconnect timeout (12s) → resetting connecting state to false");
                                mbDeviceConnecting = false;
                                ClingSdk.stopScan();
                                if (methodChannel != null) {
                                    methodChannel.invokeMethod("onDeviceDisconnected", null);
                                }
                            }
                        }, 12000);

                        if (finalClingId != null && !finalClingId.isEmpty()) {
                            ClingBleManager.connect(finalClingId);
                        } else {
                            mbDeviceConnecting = false;
                        }
                        result.success(null);
                        break;
                    }
                    case "loadDeviceData": {
                        Log.i("SYNC_FLOW", "🔥 loadDeviceData called from Flutter");
                        Log.i("TWO_MIN_SYNC", "⏱️ Flutter triggered loadDeviceData()");
                        if (mbDeviceConnected) {
                            Log.i("TWO_MIN_SYNC", "✅ Device connected → syncing");
                            ClingSdk.loadDeviceData();
                            result.success("SYNC_STARTED");
                        } else {
                            Log.w("TWO_MIN_SYNC", "⚠️ Device not connected → skip sync");
                            result.error("NO_DEVICE", "Device not connected", null);
                        }
                        break;
                    }
                    case "getSavedClingId": {
                        String savedClingId = getSharedPreferences("CLING_PREF", MODE_PRIVATE)
                                .getString("CLING_ID", null);
                        Log.i(TAG, "💾 ClingId saved in SharedPreferences="+savedClingId);
                        result.success(savedClingId);
                        break;
                    }
                    case "getWatchBattery": {
                        if (latestBatteryLevel != -1) {
                            result.success(latestBatteryLevel);
                        } else {
                            if (mbDeviceConnected) {
                                ClingSdk.loadDeviceInfo();
                            }
                            result.success(null);
                        }
                        break;
                    }
                    case "calibrateBloodPressure": {
                        try {
                            int systolic = call.argument("systolic");
                            int diastolic = call.argument("diastolic");
                            Log.i(TAG, "bpCalibration: systolic=" + systolic + ", diastolic=" + diastolic);
                            if (mbDeviceConnected) {
                                ClingSdk.bpCalibration(systolic, diastolic);
                                Map<String, Object> map = new HashMap<>();
                                map.put("success", true);
                                result.success(map);
                            } else {
                                Map<String, Object> map = new HashMap<>();
                                map.put("success", false);
                                map.put("errorCode", "NOT_CONNECTED");
                                map.put("message", "Please connect your watch before calibrating blood pressure.");
                                result.success(map);
                            }
                        } catch (Exception e) {
                            Log.e(TAG, "Error during BP calibration: " + e.getMessage(), e);
                            Map<String, Object> map = new HashMap<>();
                            map.put("success", false);
                            map.put("errorCode", "SDK_EXCEPTION");
                            map.put("message", e.getMessage());
                            result.success(map);
                        }
                        break;
                    }
                    // ================== SMART ALARM ==================
                    case "addAlarm": {
                        int hour = call.argument("hour");
                        int minute = call.argument("minute");
                        String name = call.argument("name");
                        int weekday = call.argument("weekday");
                        boolean repeatDaily = call.argument("repeatDaily");
                        boolean enable = call.argument("enable");

                        PERIPHERAL_USER_REMINDER_CONTEXT reminder =
                            new PERIPHERAL_USER_REMINDER_CONTEXT();
                        reminder.hour = hour;
                        reminder.minute = minute;
                        reminder.name = (name != null) ? name : "Alarm";
                        int nativeWeekday = convertWeekdayToNative(weekday);
                        reminder.weekday = nativeWeekday;
                        reminder.bRepeatDaily = (weekday == 127); // ⏰ Only true for Everyday (127)
                        reminder.isEnable = enable;
                        reminder.isOclockAlarm = false;

                        Log.i(TAG, "⏰ addAlarm: " + hour + ":" + minute
                              + " weekday=" + weekday + " enable=" + enable);
                        ClingSdk.addPerpheralReminderInfo(reminder);
                        result.success(null);
                        break;
                    }
                    case "removeAlarm": {
                        int hour = call.argument("hour");
                        int minute = call.argument("minute");
                        String name = call.argument("name");
                        int weekday = call.argument("weekday");
                        boolean repeatDaily = call.argument("repeatDaily");

                        PERIPHERAL_USER_REMINDER_CONTEXT reminder =
                            new PERIPHERAL_USER_REMINDER_CONTEXT();
                        reminder.hour = hour;
                        reminder.minute = minute;
                        reminder.name = (name != null) ? name : "Alarm";
                        int nativeWeekday = convertWeekdayToNative(weekday);
                        reminder.weekday = nativeWeekday;
                        reminder.bRepeatDaily = (weekday == 127); // ⏰ Only true for Everyday (127)

                        Log.i(TAG, "🗑️ removeAlarm: " + hour + ":" + minute);
                        ClingSdk.removePeripheralReminderInfo(reminder);
                        result.success(null);
                        break;
                    }
                    case "clearAllAlarms": {
                        Log.i(TAG, "🧹 Clearing all alarms");
                        ClingSdk.clearPeripheralReminderInfo();
                        result.success(null);
                        break;
                    }
                    case "saveAlarmsToNative": {
                        String alarmsJson = call.argument("alarmsJson");
                        getSharedPreferences("ALARM_PREF", MODE_PRIVATE)
                            .edit()
                            .putString("ALARM_LIST", alarmsJson)
                            .apply();
                        Log.i(TAG, "💾 Alarms saved to native prefs");
                        resyncSavedAlarms(); // ⏰ Commit all changes to the watch as a single batch
                        result.success(null);
                        break;
                    }
                    case "loadAlarmsFromNative": {
                        String json = getSharedPreferences("ALARM_PREF", MODE_PRIVATE)
                            .getString("ALARM_LIST", "[]");
                        Log.i(TAG, "📂 Loaded alarms from native prefs");
                        result.success(json);
                        break;
                    }


                    case "saveMedsAlarmsToNative": {
                        String alarmsJson = call.argument("alarmsJson");

                        getSharedPreferences("ALARM_PREF", MODE_PRIVATE)
                                .edit()
                                .putString("MEDS_ALARM_LIST", alarmsJson)
                                .apply();

                        resyncSavedMedsAlarms();

                        result.success(null);
                        break;
                    }
                    case "loadMedsAlarmsFromNative": {
                        String json = getSharedPreferences("ALARM_PREF", MODE_PRIVATE)
                            .getString("MEDS_ALARM_LIST", "[]");
                        Log.i(TAG, "📂 Loaded medication alarms from native prefs");
                        result.success(json);
                        break;
                    }
                    default:
                        result.notImplemented();
                        break;

                }
            } catch (Exception e) {
                result.error("NATIVE_ERROR", e.getMessage(), null);
            }
        });
        new EventChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                SCAN_CHANNEL
        ).setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object args, EventChannel.EventSink sink) {
                ClingBleManager.setEventSink(sink);
            }
            @Override
            public void onCancel(Object args) {
                ClingBleManager.setEventSink(null);
            }
        });
        new EventChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                MINUTE_CHANNEL
        ).setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object args, EventChannel.EventSink sink) {
                ClingBleManager.setMinuteEventSink(sink);
            }
            @Override
            public void onCancel(Object args) {
                ClingBleManager.setMinuteEventSink(null);
            }
        });
        new EventChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                DAILY_CHANNEL
        ).setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object args, EventChannel.EventSink sink) {
                Log.i("flutter_daily", "🔥 Daily listener attached");
                ClingBleManager.setDailyEventSink(sink);
            }
            @Override
            public void onCancel(Object args) {
                ClingBleManager.setDailyEventSink(null);
            }
        });
        new EventChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                SYNC_STATUS_CHANNEL
        ).setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object args, EventChannel.EventSink sink) {
                ClingBleManager.setSyncStatusSink(sink);
            }
            @Override
            public void onCancel(Object args) {
                ClingBleManager.setSyncStatusSink(null);
            }
        });
        new EventChannel(
                engine.getDartExecutor().getBinaryMessenger(),
                "cling/pair_status"
        ).setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object args, EventChannel.EventSink sink) {

                Log.i("flutter_pair", "🔥 Flutter listener attached");

                ClingBleManager.setPairStatusSink(sink);
            }
            @Override
            public void onCancel(Object args) {
                ClingBleManager.setPairStatusSink(null);
            }
        });
    }
    @Override
    protected void onResume() {
        super.onResume();
        ClingSdk.onResume(this);

    }
    @Override
    protected void onPause() {
        ClingSdk.onPause(this);
        super.onPause();
    }
    @Override
    protected void onDestroy() {
        gattHookHandler.removeCallbacks(gattHookRunnable);
//ClingSdk.stop(this);
        try {
            unregisterReceiver(bluetoothReceiver);
        } catch (Exception e) {
            Log.e(TAG, "Receiver not registered");
        }
        super.onDestroy();
    }

    private final Handler gattHookHandler = new Handler(Looper.getMainLooper());
    private final Runnable gattHookRunnable = new Runnable() {
        @Override
        public void run() {
            injectGattCallbackFilter();
            gattHookHandler.postDelayed(this, 3000);
        }
    };

    private void injectGattCallbackFilter() {
        try {
            Class<?> clazz = Class.forName("com.hicling.clingsdk.bleservice.ClingBleService");
            java.lang.reflect.Field gattField = clazz.getDeclaredField("mBluetoothGatt");
            gattField.setAccessible(true);
            android.bluetooth.BluetoothGatt gatt = (android.bluetooth.BluetoothGatt) gattField.get(null);

            if (gatt != null) {
                java.lang.reflect.Field callbackField = android.bluetooth.BluetoothGatt.class.getDeclaredField("mCallback");
                callbackField.setAccessible(true);
                android.bluetooth.BluetoothGattCallback currentCallback = (android.bluetooth.BluetoothGattCallback) callbackField.get(gatt);

                if (currentCallback != null && !(currentCallback instanceof FilteringGattCallback)) {
                    android.bluetooth.BluetoothGattCallback wrapped = new FilteringGattCallback(currentCallback);
                    callbackField.set(gatt, wrapped);
                    Log.i(TAG, "🔌 Successfully wrapped and injected BluetoothGattCallback filter!");
                }
            }
        } catch (Exception e) {
            // Ignore/debug log if device is not currently connected
        }
    }

    public static class FilteringGattCallback extends android.bluetooth.BluetoothGattCallback {
        private final android.bluetooth.BluetoothGattCallback delegate;

        public FilteringGattCallback(android.bluetooth.BluetoothGattCallback delegate) {
            this.delegate = delegate;
        }

        private boolean shouldFilter(android.bluetooth.BluetoothGattCharacteristic characteristic) {
            if (characteristic != null) {
                java.util.UUID uuid = characteristic.getUuid();
                if (uuid != null && uuid.toString().toLowerCase().contains("ffe1")) {
                    byte[] val = characteristic.getValue();
                    if (val != null && val.length > 0) {
                        if ((val[0] & 0xFF) == 0x29) { // CALLBACK_MESSAGE_IDX_PILL_REMINDER_STATUS
                            return true;
                        }
                    }
                }
            }
            return false;
        }

        private void invokeMethod(String methodName, Class<?>[] parameterTypes, Object... args) {
            try {
                java.lang.reflect.Method method = android.bluetooth.BluetoothGattCallback.class.getDeclaredMethod(methodName, parameterTypes);
                method.setAccessible(true);
                method.invoke(delegate, args);
            } catch (NoSuchMethodException e) {
                try {
                    java.lang.reflect.Method method = delegate.getClass().getDeclaredMethod(methodName, parameterTypes);
                    method.setAccessible(true);
                    method.invoke(delegate, args);
                } catch (Exception ex) {
                    // Ignore if method not found
                }
            } catch (Exception e) {
                Log.e("ClingSDK", "Error delegating method " + methodName, e);
            }
        }

        @Override
        public void onConnectionStateChange(android.bluetooth.BluetoothGatt gatt, int status, int newState) {
            invokeMethod("onConnectionStateChange", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class, int.class}, gatt, status, newState);
        }

        @Override
        public void onServicesDiscovered(android.bluetooth.BluetoothGatt gatt, int status) {
            invokeMethod("onServicesDiscovered", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class}, gatt, status);
        }

        @Override
        public void onCharacteristicRead(android.bluetooth.BluetoothGatt gatt, android.bluetooth.BluetoothGattCharacteristic characteristic, int status) {
            if (shouldFilter(characteristic)) {
                Log.w("ClingSDK", "⚠️ Filtering GATT onCharacteristicRead for 0x29 to prevent JNI crash.");
                return;
            }
            invokeMethod("onCharacteristicRead", new Class<?>[]{android.bluetooth.BluetoothGatt.class, android.bluetooth.BluetoothGattCharacteristic.class, int.class}, gatt, characteristic, status);
        }

        @Override
        public void onCharacteristicWrite(android.bluetooth.BluetoothGatt gatt, android.bluetooth.BluetoothGattCharacteristic characteristic, int status) {
            invokeMethod("onCharacteristicWrite", new Class<?>[]{android.bluetooth.BluetoothGatt.class, android.bluetooth.BluetoothGattCharacteristic.class, int.class}, gatt, characteristic, status);
        }

        @Override
        public void onCharacteristicChanged(android.bluetooth.BluetoothGatt gatt, android.bluetooth.BluetoothGattCharacteristic characteristic) {
            if (shouldFilter(characteristic)) {
                Log.w("ClingSDK", "⚠️ Filtering GATT onCharacteristicChanged for 0x29 to prevent JNI crash.");
                return;
            }
            invokeMethod("onCharacteristicChanged", new Class<?>[]{android.bluetooth.BluetoothGatt.class, android.bluetooth.BluetoothGattCharacteristic.class}, gatt, characteristic);
        }

        @Override
        public void onDescriptorRead(android.bluetooth.BluetoothGatt gatt, android.bluetooth.BluetoothGattDescriptor descriptor, int status) {
            invokeMethod("onDescriptorRead", new Class<?>[]{android.bluetooth.BluetoothGatt.class, android.bluetooth.BluetoothGattDescriptor.class, int.class}, gatt, descriptor, status);
        }

        @Override
        public void onDescriptorWrite(android.bluetooth.BluetoothGatt gatt, android.bluetooth.BluetoothGattDescriptor descriptor, int status) {
            invokeMethod("onDescriptorWrite", new Class<?>[]{android.bluetooth.BluetoothGatt.class, android.bluetooth.BluetoothGattDescriptor.class, int.class}, gatt, descriptor, status);
        }

        @Override
        public void onReliableWriteCompleted(android.bluetooth.BluetoothGatt gatt, int status) {
            invokeMethod("onReliableWriteCompleted", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class}, gatt, status);
        }

        @Override
        public void onReadRemoteRssi(android.bluetooth.BluetoothGatt gatt, int rssi, int status) {
            invokeMethod("onReadRemoteRssi", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class, int.class}, gatt, rssi, status);
        }

        @Override
        public void onMtuChanged(android.bluetooth.BluetoothGatt gatt, int mtu, int status) {
            invokeMethod("onMtuChanged", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class, int.class}, gatt, mtu, status);
        }

        public void onConnectionUpdated(android.bluetooth.BluetoothGatt gatt, int interval, int latency, int timeout, int status) {
            invokeMethod("onConnectionUpdated", new Class<?>[]{android.bluetooth.BluetoothGatt.class, int.class, int.class, int.class, int.class}, gatt, interval, latency, timeout, status);
        }
    }
}