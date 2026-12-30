package com.app.resellerbrain

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Takes a link of our website and hands it to the app that is already open.
 * Without this step Android can open a second copy of the app on top of the
 * browser that was used for the Facebook login. Shows nothing itself.
 */
class LinkActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val link = intent?.data
        if (intent?.action == Intent.ACTION_VIEW && link != null) {
            startActivity(
                Intent(Intent.ACTION_VIEW, link, this, MainActivity::class.java).addFlags(
                    // CLEAR_TOP closes the browser that lies over the app.
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                ),
            )
        }
        finish()
    }
}
