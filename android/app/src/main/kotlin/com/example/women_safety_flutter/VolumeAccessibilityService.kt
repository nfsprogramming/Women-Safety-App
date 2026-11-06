package com.example.women_safety_flutter

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.telephony.SmsManager
import android.view.KeyEvent
import android.view.accessibility.AccessibilityEvent
import android.widget.Toast
import android.Manifest
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import android.location.Location
import android.location.LocationManager
import org.json.JSONArray
import java.lang.Exception

class VolumeAccessibilityService : AccessibilityService() {

    private var volumePressCount = 0
    private var lastPressTime: Long = 0
    private val TIME_THRESHOLD = 2000 // 2 seconds

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Not used for key events
    }

    override fun onInterrupt() {
        // Service interrupted
    }

    override fun onKeyEvent(event: KeyEvent): Boolean {
        val action = event.action
        val keyCode = event.keyCode

        if (keyCode == KeyEvent.KEYCODE_VOLUME_DOWN || keyCode == KeyEvent.KEYCODE_VOLUME_UP) {
            if (action == KeyEvent.ACTION_DOWN) {
                val currentTime = System.currentTimeMillis()

                if (currentTime - lastPressTime > TIME_THRESHOLD) {
                    volumePressCount = 1
                } else {
                    volumePressCount++
                }

                lastPressTime = currentTime

                if (volumePressCount >= 3) {
                    volumePressCount = 0
                    triggerSos()
                    return true // Consume event
                }
            }
        }
        return super.onKeyEvent(event)
    }

    private fun triggerSos() {
        try {
            // Access Flutter's SharedPreferences
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val contactsJsonStr = prefs.getString("flutter.emergency_contacts", "[]")
            
            if (contactsJsonStr == null || contactsJsonStr == "[]") return

            val jsonArray = JSONArray(contactsJsonStr)
            val phoneNumbers = mutableListOf<String>()

            for (i in 0 until jsonArray.length()) {
                val contact = jsonArray.getJSONObject(i)
                val phone = contact.getString("phone")
                if (phone.isNotEmpty()) {
                    phoneNumbers.add(phone)
                }
            }

            if (phoneNumbers.isEmpty()) return

            if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS) != PackageManager.PERMISSION_GRANTED) {
                Toast.makeText(this, "SOS Failed: SMS Permission Denied!", Toast.LENGTH_LONG).show()
                return
            }

            var locationLink = "Location unavailable"
            
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED) {
                try {
                    val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
                    val location: Location? = locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER) 
                        ?: locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
                        
                    if (location != null) {
                        locationLink = "https://maps.google.com/?q=${location.latitude},${location.longitude}"
                    }
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            val message = "🚨 EMERGENCY SOS 🚨\nI am in danger and need help immediately! (Triggered via Hardware Button)\n\nMy last known location:\n$locationLink"
            
            val smsManager: SmsManager = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) {
                this.getSystemService(SmsManager::class.java)
            } else {
                @Suppress("DEPRECATION")
                SmsManager.getDefault()
            }

            for (phone in phoneNumbers) {
                smsManager.sendTextMessage(phone, null, message, null, null)
            }
            
            Toast.makeText(this, "SOS Triggered via Volume Button!", Toast.LENGTH_LONG).show()
            
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
