package com.wisnuub.kernelprofilemanager;

import android.app.Activity;
import android.os.Bundle;
import android.os.AsyncTask;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;
import java.io.DataOutputStream;
import java.io.InputStream;

/**
 * KernelProfileManager — SM8350 Lahaina
 * Switches between Battery and Performance kernel profiles at runtime.
 * Requires root access.
 */
public class MainActivity extends Activity {

    private static final String SCRIPT_PATH = "/data/local/tmp/kernel-profile-switcher.sh";
    private TextView tvStatus;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        tvStatus = findViewById(R.id.tv_status);
        Button btnBattery     = findViewById(R.id.btn_battery);
        Button btnPerformance = findViewById(R.id.btn_performance);

        btnBattery.setOnClickListener(v -> applyProfile("battery"));
        btnPerformance.setOnClickListener(v -> applyProfile("performance"));
    }

    private void applyProfile(String profile) {
        new ApplyProfileTask().execute(profile);
    }

    private class ApplyProfileTask extends AsyncTask<String, Void, String> {

        @Override
        protected String doInBackground(String... params) {
            String profile = params[0];
            try {
                // Push script to device if needed
                Process p = Runtime.getRuntime().exec("su");
                DataOutputStream os = new DataOutputStream(p.getOutputStream());

                os.writeBytes("chmod +x " + SCRIPT_PATH + "\n");
                os.writeBytes(SCRIPT_PATH + " " + profile + "\n");
                os.writeBytes("exit\n");
                os.flush();
                p.waitFor();

                InputStream is = p.getInputStream();
                byte[] b = new byte[is.available()];
                is.read(b);
                return new String(b).isEmpty() ? "Profile '" + profile + "' applied!" : new String(b);

            } catch (Exception e) {
                return "Error: " + e.getMessage();
            }
        }

        @Override
        protected void onPostExecute(String result) {
            tvStatus.setText(result);
            Toast.makeText(MainActivity.this, result, Toast.LENGTH_SHORT).show();
        }
    }
}
