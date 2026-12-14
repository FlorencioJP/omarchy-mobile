"""Generate the private IMX712 test module from this kernel's Sony driver."""
from pathlib import Path

s = Path('/work/src/drivers/media/i2c/imx386.c').read_text()
s = s.replace('IMX386', 'IMX712').replace('imx386', 'imx712').replace('0x0386', '0x0712')
s = s.replace('"sony,imx712"', '"google,gs201-camera-power-test"')
s = s.replace('"vbb", "vbuck"', '"bb", "buck"').replace('"vif", "vdig", "vana"', '"io", "ldo2", "ldo6"')
s = s.replace('s = devm_kzalloc(dev, sizeof(*s), GFP_KERNEL);', '''if ((strcmp(dev_name(dev), "5-001a") && strcmp(dev_name(dev), "4-001a")) || !device_property_present(dev, "firmware-name"))
        return -ENODEV;
    s = devm_kzalloc(dev, sizeof(*s), GFP_KERNEL);''')
s = s.replace('const char *name = imx712_supply_names[i];', '''const char *name = imx712_supply_names[i];
        if (i == 4 && !strcmp(dev_name(dev), "4-001a"))
            name = "ldo7";''')
a = s.index('fsleep(s->delays_us[0]);')
b = s.index('err_supplies:', a)
s = s[:a] + '''gpiod_set_value_cansleep(s->reset, 0);
    fsleep(1000);
    ret = pinctrl_select_state(s->pins, s->on);
    if (!ret)
        ret = clk_prepare_enable(s->mclk);
    if (ret) {
        pinctrl_select_state(s->pins, s->off);
        gpiod_set_value_cansleep(s->reset, 1);
        goto err_supplies;
    }
    fsleep(10000);
    return 0;

''' + s[b:]
a = s.index('gpiod_set_value_cansleep(s->reset, 1);', s.index('static int imx712_power_off'))
b = s.index('for (i = IMX712_NUM_SUPPLIES', a)
s = s[:a] + '''clk_disable_unprepare(s->mclk);
    pinctrl_select_state(s->pins, s->off);
    fsleep(1000);
    gpiod_set_value_cansleep(s->reset, 1);
    fsleep(1000);

    ''' + s[b:]
s = s.replace('goto err_supplies;\n\t}', 'goto err_supplies;\n\t\tfsleep(1000);\n\t}', 1)
s = '#include <linux/pinctrl/consumer.h>\n' + s
s = s.replace('struct clk *mclk;', '''struct clk *mclk;
    struct pinctrl *pins;
    struct pinctrl_state *on, *off;''')
s = s.replace('ret = imx712_load_data(s);', '''s->pins = devm_pinctrl_get(dev);
    if (IS_ERR(s->pins))
        return PTR_ERR(s->pins);
    s->on = pinctrl_lookup_state(s->pins, "on");
    s->off = pinctrl_lookup_state(s->pins, "off");
    if (IS_ERR(s->on) || IS_ERR(s->off))
        return -EINVAL;
    ret = imx712_load_data(s);''')
# shortcut: avoid zero gain in libcamera's fallback AGC until a Sony helper is available.
s = s.replace('le16_to_cpu(h->again_min)', 'max_t(u16, 1, le16_to_cpu(h->again_min))')
assert s.count('max_t(u16, 1, le16_to_cpu(h->again_min))') == 2
assert '0x0712'  in s and '"io", "ldo2", "ldo6"' in s and '5-001a' in s
Path('imx712.c').write_text(s)

s = s.replace('IMX712', 'IMX787').replace('imx712', 'imx787').replace('0x0712', '0x0787')
s = s.replace('(strcmp(dev_name(dev), "5-001a") && strcmp(dev_name(dev), "4-001a"))',
              'strcmp(dev_name(dev), "3-001a")')
s = s.replace('''        if (i == 4 && !strcmp(dev_name(dev), "4-001a"))
            name = "ldo7";''', '')
s = s.replace('"io", "ldo2", "ldo6"', '"io", "ldo5", "ldo4", "ldo1", "ldo3", "ldo8"')
s = s.replace('V4L2_MBUS_CSI2_DPHY', 'V4L2_MBUS_CSI2_CPHY')
s = s.replace('V4L2_CID_PIXEL_RATE, 1, INT_MAX', 'V4L2_CID_PIXEL_RATE, 1, U32_MAX')
s = s.replace('\t\tfsleep(1000);', '\t\tif (i >= 2 && i != 4)\n\t\t\tfsleep(1000);', 1)
s = s.replace('fsleep(10000);', 'fsleep(1000);')
s = s.replace('if (s->supplies[i])\n\t\t\tregulator_disable(s->supplies[i]);',
              'if (s->supplies[i]) {\n\t\t\tregulator_disable(s->supplies[i]);\n\t\t\tfsleep(1000);\n\t\t}')
for channel in ('R', 'B', 'GB'):
    s = s.replace(f'\t\tcci_write(s->regmap, IMX787_REG_DIGITAL_GAIN_{channel}, ctrl->val, &ret);\n', '')
assert '3-001a' in s and '4-001a' not in s and 'ldo8' in s and 'i != 4' in s
assert s.count('cci_write(s->regmap, IMX787_REG_DIGITAL_GAIN_') == 1
# Reuse the kernel's lens lifetime handling for shared sensor supplies.
other = Path('/work/src/drivers/media/i2c/s5kgn1.c').read_text()
helpers = other[other.index('static void s5kgn1_lens_get'):other.index('static int s5kgn1_enable_streams')]
s = '#include <linux/of.h>\n' + s.replace('struct imx787 {', 'struct imx787 {\n\tstruct device *lens;')
a = s.index('static int imx787_enable_streams')
b = s.index('return 0;', s.index('IMX787_MODE_STANDBY, NULL);', a))
stream = s[a:b].replace('ret = imx787_write_table(s, s->init_regs,',
                        'imx787_lens_get(s);\n\tret = imx787_write_table(s, s->init_regs,')
stream = stream.replace('pm_runtime_put(s->dev);', 'imx787_lens_put(s);\n\tpm_runtime_put(s->dev);')
assert stream.count('imx787_lens_get(s)') == 1 and stream.count('imx787_lens_put(s)') == 2
s = s[:a] + helpers.replace('s5kgn1', 'imx787') + stream + s[b:]
Path('imx787.c').write_text(s)
