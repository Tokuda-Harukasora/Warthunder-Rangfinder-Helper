package com.example.rangefinder;

import android.app.Activity;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import java.util.Locale;

/**
 * 地图测距：输入两点间的水平/垂直距离（像素）与比例尺（每 p 像素 = N 米），
 * 计算两点间的实际直线距离（米）。
 *
 * 公式：直线距离(米) = sqrt(x^2 + y^2) * N / p
 */
public class MainActivity extends Activity {

    private EditText etX;
    private EditText etY;
    private EditText etP;
    private EditText etN;
    private TextView tvResult;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        etX = findViewById(R.id.et_x);
        etY = findViewById(R.id.et_y);
        etP = findViewById(R.id.et_p);
        etN = findViewById(R.id.et_n);
        tvResult = findViewById(R.id.tv_result);

        Button btnCalc = findViewById(R.id.btn_calc);
        btnCalc.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                calc();
            }
        });

        // 清空键：只清空输入，不影响其他输入框
        findViewById(R.id.btn_clear_x).setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                etX.setText("");
            }
        });
        findViewById(R.id.btn_clear_y).setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                etY.setText("");
            }
        });
        findViewById(R.id.btn_clear_scale).setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                etP.setText("");
                etN.setText("");
            }
        });
    }

    /** 计算并显示结果；输入非法时提示而不清零，方便修正后重算。 */
    private void calc() {
        Double x = parse(etX);
        Double y = parse(etY);
        Double p = parse(etP);
        Double n = parse(etN);

        if (x == null || y == null || p == null || n == null) {
            toast("请完整填写所有输入框（数字）");
            return;
        }
        if (p <= 0) {
            toast("比例尺 p 必须大于 0");
            return;
        }

        double pixelDist = Math.sqrt(x * x + y * y);
        double meters = pixelDist * n / p;
        tvResult.setText(String.format(Locale.US, "直线距离：%.2f 米", meters));
    }

    /** 解析输入框为 double；为空或非法时返回 null。 */
    private Double parse(EditText et) {
        String s = et.getText().toString().trim();
        if (TextUtils.isEmpty(s)) {
            return null;
        }
        try {
            return Double.parseDouble(s);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private void toast(String msg) {
        Toast.makeText(this, msg, Toast.LENGTH_SHORT).show();
    }
}
