package com.braincrown.brain_crown

import android.content.Context
import android.content.pm.PackageManager
import java.security.MessageDigest

/**
 * The SHA-1 of every key that signed this copy of the game, as Firebase
 * writes them. Null if the phone doesn't say.
 */
fun copyCode(context: Context): String? =
    context.packageManager
        .getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
        .signingInfo
        ?.apkContentsSigners
        ?.joinToString("\n") { signer ->
            MessageDigest.getInstance("SHA-1")
                .digest(signer.toByteArray())
                .joinToString(":") { "%02X".format(it) }
        }
