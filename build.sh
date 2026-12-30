#!/bin/sh
# StrangeBox udhcpc hook (BusyBox ash, POSIX sh)

interface="${interface:?udhcpc: interface not set}"
RESOLV_CONF=/etc/resolv.conf

case "$1" in
    deconfig)
        ip addr flush dev "$interface" 2>/dev/null || true
        ip route flush dev "$interface" 2>/dev/null || \
            ip route del default dev "$interface" 2>/dev/null || true
        : > "$RESOLV_CONF" 2>/dev/null || true
        ;;

    bound|renew)
        # BusyBox udhcpc exports the netmask as $subnet, not $mask.
        MASK="${mask:-${subnet:-24}}"

        ip addr replace "$ip/$MASK" dev "$interface" 2>/dev/null || \
            ip addr add  "$ip/$MASK" dev "$interface" 2>/dev/null || true

        ROUTER="${router%% *}"
        if [ -n "$ROUTER" ]; then
            ip route replace default via "$ROUTER" dev "$interface" 2>/dev/null || \
                ip route add  default via "$ROUTER" dev "$interface" 2>/dev/null || true
        fi

        {
            [ -n "$domain" ] && printf 'search %s\n' "$domain"
            if [ -n "$dns" ]; then
                for d in $dns; do
                    printf 'nameserver %s\n' "$d"
                done
            else
                printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n'
            fi
        } > "$RESOLV_CONF"
        ;;
esac

exit 0
