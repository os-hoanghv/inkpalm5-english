"""Rewrite ResStringPool chunks (resources.arsc global pool, binary XML pool) with replaced strings.
String indices are kept, so every reference stays valid."""
import struct

def _read_pool(data, pos):
    ctype, hsize, csize = struct.unpack_from('<HHI', data, pos)
    assert ctype == 0x0001
    count, scount, flags, sstart, ystart = struct.unpack_from('<IIIII', data, pos + 8)
    utf8 = bool(flags & 0x100)
    offs = struct.unpack_from('<%dI' % count, data, pos + hsize)
    soffs = struct.unpack_from('<%dI' % scount, data, pos + hsize + 4 * count)
    strs = []
    for o in offs:
        p = pos + sstart + o
        if utf8:
            n = data[p]; p += 2 if n & 0x80 else 1
            n = data[p]
            if n & 0x80:
                n = ((n & 0x7f) << 8) | data[p + 1]; p += 2
            else:
                p += 1
            strs.append(data[p:p + n].decode('utf-8'))
        else:
            n = struct.unpack_from('<H', data, p)[0]; p += 2
            if n & 0x8000:
                n = ((n & 0x7fff) << 16) | struct.unpack_from('<H', data, p)[0]; p += 2
            strs.append(data[p:p + 2 * n].decode('utf-16le'))
    styles = data[pos + ystart:pos + csize] if scount else b''
    return dict(hsize=hsize, flags=flags, utf8=utf8, strs=strs, soffs=soffs, styles=styles, csize=csize)

def _enc(s, utf8):
    if utf8:
        b = s.encode('utf-8')
        u16 = len(s.encode('utf-16le')) // 2
        def ln(n):
            assert n < 0x8000
            return bytes([n]) if n < 0x80 else bytes([0x80 | (n >> 8), n & 0xff])
        return ln(u16) + ln(len(b)) + b + b'\0'
    b = s.encode('utf-16le')
    n = len(b) // 2
    pre = struct.pack('<H', n) if n < 0x8000 else struct.pack('<HH', 0x8000 | (n >> 16), n & 0xffff)
    return pre + b + b'\0\0'

def _build(p, strs):
    count, scount = len(strs), len(p['soffs'])
    body = bytearray(); offs = []
    for s in strs:
        offs.append(len(body)); body += _enc(s, p['utf8'])
    while len(body) % 4:
        body.append(0)
    hsize = p['hsize']
    sstart = hsize + 4 * count + 4 * scount
    ystart = sstart + len(body) if scount else 0
    total = sstart + len(body) + len(p['styles'])
    out = bytearray(struct.pack('<HHI', 0x0001, hsize, total))
    out += struct.pack('<IIIII', count, scount, p['flags'], sstart, ystart)
    out += b'\0' * (hsize - 28)
    out += struct.pack('<%dI' % count, *offs)
    out += struct.pack('<%dI' % scount, *p['soffs'])
    out += body + p['styles']
    return bytes(out)

def replace_in_file(data, pool_pos, mapping, used=None):
    """data: whole arsc (pool_pos=12) or AXML (pool_pos=8). mapping: exact old string -> new."""
    p = _read_pool(data, pool_pos)
    strs = list(p['strs']); n = 0
    for i, s in enumerate(strs):
        if s in mapping:
            strs[i] = mapping[s]; n += 1
            if used is not None:
                used.add(s)
    if not n:
        return data, 0
    new = _build(p, strs)
    out = bytearray(data[:pool_pos]) + new + data[pool_pos + p['csize']:]
    struct.pack_into('<I', out, 4, len(out))
    return bytes(out), n

def strings(data, pool_pos):
    return _read_pool(data, pool_pos)['strs']
