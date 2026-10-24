package com.example.women_safety_flutter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.telephony.SmsManager
import android.widget.Toast
import org.json.JSONArray
import java.lang.Exception
import android.Manifest
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import android.util.Log

class SmsBroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "com.example.women_safety.SEND_SOS") {
            val message = intent.getStringExtra("message") ?: "🚨 EMERGENCY SOS 🚨"
            
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.SEND_SMS) != PackageManager.PERMISSION_GRANTED) {
                Log.e("SmsReceiver", "SMS Permission denied")
                return
            }

            try {
                val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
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

                val smsManager: SmsManager = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) {
                    context.getSystemService(SmsManager::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    SmsManager.getDefault()
                }

                for (phone in phoneNumbers) {
                    val parts = smsManager.divideMessage(message)
                    smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
                }
                
                Log.d("SmsReceiver", "SOS SMS sent successfully to ${phoneNumbers.size} contacts")
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
