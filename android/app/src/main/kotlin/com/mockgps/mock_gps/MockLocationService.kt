package com.mockgps.mock_gps

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import androidx.core.app.NotificationCompat

class MockLocationService : Service() {

    private val CHANNEL_ID = "MockLocationServiceChannel"
    private var locationManager: LocationManager? = null
    private val mockProviderNames = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
    private var isMocking = false
    private val handler = Handler(Looper.getMainLooper())
    private var mockRunnable: Runnable? = null

    override fun onCreate() {
        super.onCreate()
        locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action == "START_MOCK_LOCATION") {
            val lat = intent.getDoubleExtra("lat", 0.0)
            val lng = intent.getDoubleExtra("lng", 0.0)
            startMocking(lat, lng)
            val notification = createNotification("Mock Location Active: $lat, $lng")
            startForeground(1, notification)
        } else if (action == "STOP_MOCK_LOCATION") {
            stopMocking()
            stopForeground(true)
            stopSelf()
        }
        return START_NOT_STICKY
    }

    private fun startMocking(lat: Double, lng: Double) {
        if (isMocking) {
            mockRunnable?.let { handler.removeCallbacks(it) }
        }
        
        try {
            // Remove existing providers if they exist to ensure a clean slate
            mockProviderNames.forEach { provider ->
                try {
                    locationManager?.removeTestProvider(provider)
                } catch (e: Exception) {
                    // Ignore if it doesn't exist
                }

                // powerRequirement = 1 (POWER_LOW), accuracy = 1 (ACCURACY_FINE)
                locationManager?.addTestProvider(
                    provider,
                    false, false, false, false, true, true, true, 1, 1
                )
                locationManager?.setTestProviderEnabled(provider, true)
            }
            
            isMocking = true

            mockRunnable = object : Runnable {
                override fun run() {
                    if (isMocking) {
                        mockProviderNames.forEach { provider ->
                            val location = Location(provider).apply {
                                latitude = lat
                                longitude = lng
                                accuracy = 3.0f
                                time = System.currentTimeMillis()
                                elapsedRealtimeNanos = SystemClock.elapsedRealtimeNanos()
                            }
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                location.verticalAccuracyMeters = 3.0f
                                location.speedAccuracyMetersPerSecond = 1.0f
                                location.bearingAccuracyDegrees = 1.0f
                            }
                            try {
                                locationManager?.setTestProviderLocation(provider, location)
                            } catch (e: Exception) {
                                e.printStackTrace()
                            }
                        }
                        handler.postDelayed(this, 1000)
                    }
                }
            }
            handler.post(mockRunnable!!)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun stopMocking() {
        isMocking = false
        mockRunnable?.let { handler.removeCallbacks(it) }
        mockProviderNames.forEach { provider ->
            try {
                locationManager?.removeTestProvider(provider)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    override fun onDestroy() {
        stopMocking()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "Mock Location Service",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }

    private fun createNotification(contentText: String): Notification {
        val iconRes = resources.getIdentifier("ic_launcher", "mipmap", packageName)
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Mock GPS Active")
            .setContentText(contentText)
            .setSmallIcon(if (iconRes != 0) iconRes else android.R.drawable.ic_dialog_map)
            .build()
    }
}
