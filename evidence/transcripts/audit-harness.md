# Audit Pattern Harness: Caller-supplied callback accepted by a realm

- id: `stampback-callback-param`
- rule: `callback_param`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.23s
```


# Audit Pattern Harness: cur.Previous without cur.IsCurrent

- id: `stampback-current-guard`
- rule: `current_guard`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.27s
```


# Audit Pattern Harness: Exported pointer exposes mutable state

- id: `stampback-exported-pointer-leak`
- rule: `exported_pointer_leak`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.27s
```


# Audit Pattern Harness: Interface method exposes cur realm

- id: `stampback-interface-realm-param`
- rule: `interface_realm_param`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.24s
```


# Audit Pattern Harness: OriginCaller used as authorization identity

- id: `stampback-origin-caller-auth`
- rule: `origin_caller_auth`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	22.98s
```


# Audit Pattern Harness: OriginSend without IsUserCall guard

- id: `stampback-payment-user-call`
- rule: `payment_user_call`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.16s
```


# Audit Pattern Harness: Pointer to a /p/-type with mutation methods returned from a realm

- id: `stampback-pkg-mutable-pointer`
- rule: `pkg_mutable_pointer`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.22s
```


# Audit Pattern Harness: Render depends on map iteration order

- id: `stampback-render-map-iteration`
- rule: `render_map_iteration`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.16s
```


# Audit Pattern Harness: Render path echoed into markdown

- id: `stampback-render-markdown`
- rule: `render_markdown_escape`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.03s
```


# Audit Pattern Harness: unsafe.PreviousRealm() alongside a cur realm parameter

- id: `stampback-unsafe-previous-realm`
- rule: `unsafe_previous_realm`
- status: `PASS`

## stampback: PASS

- path: `/home/mdlog/Project-MDlabs/Dorahacks/gno/stampback/realm`
- gno test: want `pass`, ok `true`
- pattern hits: got `0`, want `0`

```text
ok      . 	23.08s
```

