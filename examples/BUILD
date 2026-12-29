config_setting(
    name = "linux_x86_64",
    constraint_values = [
        "@platforms//os:linux",
        "@platforms//cpu:x86_64",
    ],
)

config_setting(
    name = "linux_aarch64",
    constraint_values = [
        "@platforms//os:linux",
        "@platforms//cpu:aarch64",
    ],
)

config_setting(
    name = "macos_x86_64",
    constraint_values = [
        "@platforms//os:macos",
        "@platforms//cpu:x86_64",
    ],
)

config_setting(
    name = "macos_aarch64",
    constraint_values = [
        "@platforms//os:macos",
        "@platforms//cpu:aarch64",
    ],
)

alias(
    name = "consul_bin",
    actual = select({
        ":linux_x86_64": "@consul_linux_amd64//:consul",
        ":linux_aarch64": "@consul_linux_aarch64//:consul",
        ":macos_x86_64": "@consul_macosx_amd64//:consul",
        ":macos_aarch64": "@consul_macosx_aarch64//:consul",
    }),
)

sh_test(
    name = "consul_version_test",
    srcs = ["test_consul.sh"],
    args = ["$(location :consul_bin)"],
    data = [":consul_bin"],
    target_compatible_with = select({
        ":linux_x86_64": [],
        ":linux_aarch64": [],
        ":macos_x86_64": [],
        ":macos_aarch64": [],
        "//conditions:default": ["@platforms//:incompatible"],
    }),
)
