EmergencyTracker = EmergencyTracker or {}

function EmergencyTracker.debug(message, ...)
    if not Config.Debug then return end
    print(('[emergency_tracker] ' .. message):format(...))
end

function EmergencyTracker.jobConfig(jobName)
    return jobName and Config.EmergencyJobs[jobName] or nil
end

function EmergencyTracker.gradeLevel(job)
    if not job or not job.grade then return 0 end
    if type(job.grade) == 'number' then return job.grade end
    return tonumber(job.grade.level or job.grade.grade) or 0
end

function EmergencyTracker.replaceTokens(template, values)
    return (template:gsub('{([%w_]+)}', function(key)
        local value = values[key]
        return value == nil and '' or tostring(value)
    end))
end

