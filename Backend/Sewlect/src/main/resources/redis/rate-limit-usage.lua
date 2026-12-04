local count = redis.call('GET', KEYS[1])
if not count then
    return {0, -2}
end
return {tonumber(count), redis.call('PTTL', KEYS[1])}
