// SPDX-License-Identifier: GPL-2.0-only
// Temporary until the MCLK pin groups are in the boot DT. Samsung builds
// the mux function table only at probe. Pin configuration remains dynamic.
#include <linux/module.h>
#include <linux/of.h>
#include <linux/pinctrl/machine.h>
#include <linux/i2c.h>

static unsigned long on[] = { 2 << 8 }; /* Samsung PINCFG_PACK(FUNC, 2) */
static unsigned long off[] = { 1 << 8 };
#define CLK_PIN(dev, pin) \
    PIN_MAP_CONFIGS_PIN(dev, "on", "10840000.pinctrl", pin, on), \
    PIN_MAP_CONFIGS_PIN(dev, "off", "10840000.pinctrl", pin, off)
static const struct pinctrl_map maps[] = {
    CLK_PIN("3-001a", "gpp9-0"),
    CLK_PIN("4-001a", "gpp5-0"),
    CLK_PIN("5-001a", "gpp3-0"),
};

static int __init lynx_mclk_init(void)
{
    int i;

    if (!of_machine_is_compatible("google,gs201-lynx"))
        return -ENODEV;
    for (i = 0; i < 3; i++) {
        struct device *dev = bus_find_device_by_name(&i2c_bus_type, NULL,
                                                     maps[2*i].dev_name);
        char path[80], actual[80];
        bool ok;

        if (!dev)
            return -ENODEV;
        snprintf(path, sizeof(path), "/soc@0/usi@109%d00c0/i2c@109%d0000/camera@1a", i, i);
        snprintf(actual, sizeof(actual), "%pOF", dev->of_node);
        ok = of_device_is_compatible(dev->of_node, "google,gs201-camera-power-test") &&
             !strcmp(actual, path);
        put_device(dev);
        if (!ok)
            return -EINVAL;
    }
    return pinctrl_register_mappings(maps, ARRAY_SIZE(maps));
}
module_init(lynx_mclk_init);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Pixel 7a camera clock pin states for late overlay tests");
