classdef Renege < Event
    % Departure Subclass of Event that represents the departure of a
    % Customer.

    properties
        % ServerIndex - Index of the service station from which the
        % departure occurred
        Customer; %EDIT
    end
    methods
        function obj = Renege(Time, Customer) %EDIT
            % Departure - Construct a departure event from a time and
            % server index.
            arguments
                Time = 0.0;
                Customer = 0;   %EDIT
            end
            
            % MATLAB-ism: This incantation is how to invoke the superclass
            % constructor.
            obj = obj@Event(Time);

            obj.Customer = Customer; %EDIT
        end
        function varargout = visit(obj, other)
            % visit - Call handle_renege

            % MATLAB-ism: This incantation means whatever is returned by
            % the call to handle_departure is returned by this visit
            % method.
            [varargout{1:nargout}] = handle_renege(other, obj);  %EDIT
        end
    end
end